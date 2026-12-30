import os
from fastapi import FastAPI, Depends, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy.orm import Session
from sqlalchemy import select, func
from .db import Base, engine, get_db, SessionLocal
from .models import (User, Region, EmployeeRegion, Customer, Meter, CommissionRule,
    Invoice, InvoiceCommission, CustomerTransaction, EmployeeTransaction, AuditLog)
from .schemas import *
from .security import hash_password, verify_password, create_token, current_user, require_admin

app = FastAPI(title="سقياك لدارك API", version="1.0.0")
origins = os.getenv("CORS_ORIGINS", "*").split(",")
app.add_middleware(CORSMiddleware, allow_origins=origins, allow_credentials=True,
                   allow_methods=["*"], allow_headers=["*"])

@app.on_event("startup")
def startup():
    Base.metadata.create_all(bind=engine)
    db = SessionLocal()
    try:
        phone = os.getenv("BOOTSTRAP_ADMIN_PHONE", "777000000")
        if not db.scalar(select(User).where(User.phone == phone)):
            admin = User(name="مدير النظام", phone=phone,
                password_hash=hash_password(os.getenv("BOOTSTRAP_ADMIN_PASSWORD", "ChangeMe123!")),
                role="admin", permission="admin")
            db.add(admin); db.commit()
    finally: db.close()

def can_write(user: User):
    if user.role != "admin" and user.permission != "write":
        raise HTTPException(403, "صلاحية القراءة فقط")

def area_allowed(db: Session, user: User, region_id: int):
    if user.role == "admin": return
    allowed = db.scalar(select(EmployeeRegion.id).where(
        EmployeeRegion.employee_id == user.id, EmployeeRegion.region_id == region_id))
    if not allowed: raise HTTPException(403, "لا تملك صلاحية هذه المنطقة")

def log(db, user, action, entity, entity_id, details=""):
    db.add(AuditLog(actor_id=user.id, action=action, entity=entity,
                    entity_id=str(entity_id), details=details))

@app.get("/health")
def health(): return {"status":"ok","service":"siqyak-lidak-api","version":"1.0.0"}

@app.post("/api/v1/auth/login")
def login(data: LoginIn, db: Session = Depends(get_db)):
    user = db.scalar(select(User).where(User.phone == data.phone, User.active == True))
    if not user or not verify_password(data.password, user.password_hash):
        raise HTTPException(401, "رقم الهاتف أو كلمة المرور غير صحيحة")
    return {"access_token":create_token(user),"token_type":"bearer",
            "user":{"id":user.id,"name":user.name,"phone":user.phone,
                    "role":user.role,"permission":user.permission}}

@app.get("/api/v1/me")
def me(user: User = Depends(current_user)):
    return {"id":user.id,"name":user.name,"phone":user.phone,
            "role":user.role,"permission":user.permission}

@app.post("/api/v1/users")
def create_user(data: UserIn, db: Session = Depends(get_db), admin: User = Depends(require_admin)):
    if db.scalar(select(User).where(User.phone == data.phone)):
        raise HTTPException(409, "رقم الهاتف مستخدم")
    u = User(name=data.name, phone=data.phone, password_hash=hash_password(data.password),
             role=data.role, permission=data.permission)
    db.add(u); db.flush()
    for rid in data.region_ids:
        if not db.get(Region, rid): raise HTTPException(404, f"المنطقة {rid} غير موجودة")
        db.add(EmployeeRegion(employee_id=u.id, region_id=rid))
    log(db, admin, "create", "user", u.id); db.commit()
    return {"id":u.id,"name":u.name,"role":u.role,"permission":u.permission}

@app.get("/api/v1/users")
def list_users(db: Session = Depends(get_db), user: User = Depends(current_user)):
    if user.role != "admin": raise HTTPException(403, "للمدير فقط")
    return [{"id":u.id,"name":u.name,"phone":u.phone,"role":u.role,
             "permission":u.permission,"active":u.active} for u in db.scalars(select(User)).all()]

@app.post("/api/v1/regions")
def create_region(data: RegionIn, db: Session = Depends(get_db), user: User = Depends(current_user)):
    can_write(user)
    if user.role != "admin": raise HTTPException(403, "إضافة المناطق للمدير فقط")
    r = Region(**data.model_dump()); db.add(r); db.flush()
    log(db,user,"create","region",r.id); db.commit()
    return {"id":r.id, **data.model_dump()}

@app.get("/api/v1/regions")
def list_regions(db: Session = Depends(get_db), user: User = Depends(current_user)):
    if user.role != "admin":
        ids = select(EmployeeRegion.region_id).where(EmployeeRegion.employee_id == user.id)
        rows = db.scalars(select(Region).where(Region.id.in_(ids), Region.active == True)).all()
    else: rows = db.scalars(select(Region).where(Region.active == True)).all()
    return [{"id":r.id,"name":r.name,"price_per_liter":r.price_per_liter,"fixed_fee":r.fixed_fee} for r in rows]

@app.post("/api/v1/customers")
def create_customer(data: CustomerIn, db: Session = Depends(get_db), user: User = Depends(current_user)):
    can_write(user); area_allowed(db,user,data.region_id)
    if not db.get(Region,data.region_id): raise HTTPException(404,"المنطقة غير موجودة")
    c = Customer(**data.model_dump()); db.add(c); db.flush()
    if c.opening_balance:
        db.add(CustomerTransaction(customer_id=c.id,kind="opening",debit=max(c.opening_balance,0),
            credit=max(-c.opening_balance,0),description="رصيد افتتاحي"))
    log(db,user,"create","customer",c.id); db.commit()
    return {"id":c.id,"name":c.name,"region_id":c.region_id}

@app.get("/api/v1/customers")
def list_customers(db: Session = Depends(get_db), user: User = Depends(current_user)):
    q = select(Customer).where(Customer.active == True)
    if user.role != "admin":
        ids = select(EmployeeRegion.region_id).where(EmployeeRegion.employee_id == user.id)
        q = q.where(Customer.region_id.in_(ids))
    return [{"id":c.id,"name":c.name,"phone":c.phone,"address":c.address,
             "region_id":c.region_id} for c in db.scalars(q.order_by(Customer.name)).all()]

@app.post("/api/v1/meters")
def create_meter(data: MeterIn, db: Session = Depends(get_db), user: User = Depends(current_user)):
    can_write(user)
    c = db.get(Customer,data.customer_id)
    if not c: raise HTTPException(404,"العميل غير موجود")
    area_allowed(db,user,c.region_id)
    if db.scalar(select(Meter).where(Meter.serial_number == data.serial_number)):
        raise HTTPException(409,"رقم العداد موجود")
    m = Meter(**data.model_dump()); db.add(m); db.commit()
    return {"id":m.id,"serial_number":m.serial_number,"last_reading":m.last_reading}

@app.get("/api/v1/meters")
def list_meters(customer_id: int | None = None, db: Session = Depends(get_db), user: User = Depends(current_user)):
    q = select(Meter).where(Meter.active == True)
    if customer_id: q = q.where(Meter.customer_id == customer_id)
    rows = db.scalars(q).all()
    result=[]
    for m in rows:
        c=db.get(Customer,m.customer_id)
        if c:
            try: area_allowed(db,user,c.region_id)
            except HTTPException: continue
        result.append({"id":m.id,"customer_id":m.customer_id,"serial_number":m.serial_number,"last_reading":m.last_reading})
    return result

@app.post("/api/v1/commission-rules")
def create_rule(data: CommissionRuleIn, db: Session = Depends(get_db), admin: User = Depends(require_admin)):
    if not db.get(Region,data.region_id): raise HTTPException(404,"المنطقة غير موجودة")
    emp=db.get(User,data.employee_id)
    if not emp or emp.role != "employee": raise HTTPException(404,"الموظف غير موجود")
    rule=CommissionRule(**data.model_dump()); db.add(rule); db.commit()
    return {"id":rule.id, **data.model_dump()}

@app.get("/api/v1/commission-rules")
def list_rules(region_id: int, db: Session = Depends(get_db), user: User = Depends(current_user)):
    area_allowed(db,user,region_id)
    rows=db.scalars(select(CommissionRule).where(CommissionRule.region_id==region_id,CommissionRule.active==True)).all()
    return [{"id":r.id,"employee_id":r.employee_id,"title":r.title,"mode":r.mode,"value":r.value} for r in rows]

@app.post("/api/v1/invoices")
def create_invoice(data: InvoiceIn, db: Session = Depends(get_db), user: User = Depends(current_user)):
    can_write(user)
    existing=db.scalar(select(Invoice).where(Invoice.client_operation_id==data.client_operation_id))
    if existing:
        return {"id":existing.id,"invoice_number":existing.invoice_number,"total":existing.total,"duplicate":True}
    customer=db.get(Customer,data.customer_id)
    meter=db.get(Meter,data.meter_id)
    if not customer or not meter or meter.customer_id != customer.id:
        raise HTTPException(404,"العميل أو العداد غير صحيح")
    area_allowed(db,user,customer.region_id)
    region=db.get(Region,customer.region_id)
    if data.current_reading < meter.last_reading:
        raise HTTPException(422,"القراءة الحالية أقل من القراءة السابقة")
    liters=round(data.current_reading-meter.last_reading,3)
    total=round(liters*region.price_per_liter+region.fixed_fee,2)
    if data.paid > total: raise HTTPException(422,"المبلغ المدفوع أكبر من قيمة الفاتورة")
    inv=Invoice(client_operation_id=data.client_operation_id,
        invoice_number=f"SL-{__import__('uuid').uuid4().hex[:10].upper()}",
        customer_id=customer.id,meter_id=meter.id,region_id=region.id,
        previous_reading=meter.last_reading,current_reading=data.current_reading,
        liters=liters,unit_price=region.price_per_liter,total=total,paid=data.paid,
        status="paid" if data.paid >= total else ("partial" if data.paid else "unpaid"),
        notes=data.notes,created_by=user.id)
    db.add(inv); db.flush()
    db.add(CustomerTransaction(customer_id=customer.id,invoice_id=inv.id,kind="invoice",
        debit=total,credit=0,description=f"فاتورة {inv.invoice_number}"))
    if data.paid:
        db.add(CustomerTransaction(customer_id=customer.id,invoice_id=inv.id,kind="payment",
            debit=0,credit=data.paid,description=f"دفعة على {inv.invoice_number}"))
    shares=data.commission_shares
    if not shares:
        rules=db.scalars(select(CommissionRule).where(CommissionRule.region_id==region.id,CommissionRule.active==True)).all()
        shares=[CommissionShareIn(employee_id=r.employee_id,title=r.title,mode=r.mode,value=r.value) for r in rules]
    commission_total=0
    saved=[]
    for share in shares:
        emp=db.get(User,share.employee_id)
        if not emp or emp.role!="employee": raise HTTPException(422,"موظف عمولة غير صالح")
        if share.mode=="percentage": amount=total*share.value/100
        elif share.mode=="liter": amount=liters*share.value
        else: amount=share.value
        amount=round(amount,2); commission_total+=amount
        db.add(InvoiceCommission(invoice_id=inv.id,employee_id=emp.id,title=share.title,
            mode=share.mode,basis_value=share.value,amount=amount))
        db.add(EmployeeTransaction(employee_id=emp.id,invoice_id=inv.id,kind="commission",
            debit=0,credit=amount,description=f"عمولة {share.title} - {inv.invoice_number}"))
        saved.append({"employee_id":emp.id,"employee_name":emp.name,"title":share.title,"amount":amount})
    meter.last_reading=data.current_reading
    log(db,user,"create","invoice",inv.id, f"total={total}; liters={liters}")
    db.commit()
    return {"id":inv.id,"invoice_number":inv.invoice_number,"liters":liters,
        "unit_price":region.price_per_liter,"total":total,"paid":data.paid,
        "balance":round(total-data.paid,2),"commissions":saved,"commission_total":round(commission_total,2)}

@app.get("/api/v1/invoices")
def list_invoices(customer_id: int | None=None, db: Session=Depends(get_db), user: User=Depends(current_user)):
    q=select(Invoice).order_by(Invoice.id.desc())
    if customer_id: q=q.where(Invoice.customer_id==customer_id)
    rows=db.scalars(q.limit(300)).all(); out=[]
    for x in rows:
        try: area_allowed(db,user,x.region_id)
        except HTTPException: continue
        out.append({"id":x.id,"invoice_number":x.invoice_number,"customer_id":x.customer_id,
            "liters":x.liters,"total":x.total,"paid":x.paid,"balance":round(x.total-x.paid,2),
            "created_at":x.created_at.isoformat()})
    return out

@app.post("/api/v1/customers/{customer_id}/payments")
def customer_payment(customer_id:int,data:PaymentIn,db:Session=Depends(get_db),user:User=Depends(current_user)):
    can_write(user); c=db.get(Customer,customer_id)
    if not c: raise HTTPException(404,"العميل غير موجود")
    area_allowed(db,user,c.region_id)
    tx=CustomerTransaction(customer_id=c.id,kind="payment",debit=0,credit=data.amount,description=data.description)
    db.add(tx); db.commit()
    return {"id":tx.id,"amount":data.amount}

@app.get("/api/v1/customers/{customer_id}/statement")
def customer_statement(customer_id:int,db:Session=Depends(get_db),user:User=Depends(current_user)):
    c=db.get(Customer,customer_id)
    if not c: raise HTTPException(404,"العميل غير موجود")
    area_allowed(db,user,c.region_id)
    rows=db.scalars(select(CustomerTransaction).where(CustomerTransaction.customer_id==c.id).order_by(CustomerTransaction.id)).all()
    balance=0; out=[]
    for x in rows:
        balance += x.debit-x.credit
        out.append({"date":x.created_at.isoformat(),"kind":x.kind,"description":x.description,
                    "debit":x.debit,"credit":x.credit,"balance":round(balance,2)})
    return {"customer":{"id":c.id,"name":c.name,"phone":c.phone},"rows":out,"balance":round(balance,2)}

@app.get("/api/v1/employees/{employee_id}/statement")
def employee_statement(employee_id:int,db:Session=Depends(get_db),user:User=Depends(current_user)):
    if user.role!="admin" and user.id!=employee_id: raise HTTPException(403,"غير مصرح")
    rows=db.scalars(select(EmployeeTransaction).where(EmployeeTransaction.employee_id==employee_id).order_by(EmployeeTransaction.id)).all()
    balance=0; out=[]
    for x in rows:
        balance += x.credit-x.debit
        out.append({"date":x.created_at.isoformat(),"kind":x.kind,"description":x.description,
                    "debit":x.debit,"credit":x.credit,"balance":round(balance,2)})
    return {"rows":out,"balance":round(balance,2)}

@app.post("/api/v1/employees/{employee_id}/payouts")
def employee_payout(employee_id:int,data:PayoutIn,db:Session=Depends(get_db),admin:User=Depends(require_admin)):
    emp=db.get(User,employee_id)
    if not emp: raise HTTPException(404,"الموظف غير موجود")
    earned=db.scalar(select(func.coalesce(func.sum(EmployeeTransaction.credit-EmployeeTransaction.debit),0)).where(EmployeeTransaction.employee_id==employee_id))
    if data.amount > earned: raise HTTPException(422,"مبلغ الصرف أكبر من مستحقات الموظف")
    tx=EmployeeTransaction(employee_id=employee_id,kind="payout",debit=data.amount,credit=0,description=data.description)
    db.add(tx); db.commit()
    return {"id":tx.id,"paid":data.amount}

@app.get("/api/v1/dashboard")
def dashboard(db:Session=Depends(get_db),user:User=Depends(current_user)):
    invq=select(Invoice)
    if user.role!="admin":
        ids=select(EmployeeRegion.region_id).where(EmployeeRegion.employee_id==user.id)
        invq=invq.where(Invoice.region_id.in_(ids))
    invoices=db.scalars(invq).all()
    return {"customers":db.scalar(select(func.count(Customer.id))) or 0,
        "invoices_count":len(invoices),"sales_total":round(sum(i.total for i in invoices),2),
        "collected_total":round(sum(i.paid for i in invoices),2),
        "outstanding_total":round(sum(i.total-i.paid for i in invoices),2)}

@app.get("/api/v1/notifications/whatsapp-link")
def whatsapp_link(phone:str,message:str,user:User=Depends(current_user)):
    digits="".join(ch for ch in phone if ch.isdigit())
    if not digits: raise HTTPException(422,"رقم الهاتف غير صالح")
    from urllib.parse import quote
    return {"url":f"https://wa.me/{digits}?text={quote(message)}"}

@app.get("/api/v1/audit")
def audit(db:Session=Depends(get_db),admin:User=Depends(require_admin)):
    rows=db.scalars(select(AuditLog).order_by(AuditLog.id.desc()).limit(500)).all()
    return [{"id":x.id,"actor_id":x.actor_id,"action":x.action,"entity":x.entity,
             "entity_id":x.entity_id,"details":x.details,"created_at":x.created_at.isoformat()} for x in rows]
