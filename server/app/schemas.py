from pydantic import BaseModel, Field
from typing import Literal

class LoginIn(BaseModel):
    phone: str
    password: str

class RegionIn(BaseModel):
    name: str
    price_per_liter: float = Field(ge=0)
    fixed_fee: float = Field(default=0, ge=0)

class UserIn(BaseModel):
    name: str
    phone: str
    password: str = Field(min_length=8)
    role: Literal["admin","employee"] = "employee"
    permission: Literal["admin","write","read"] = "read"
    region_ids: list[int] = []

class CustomerIn(BaseModel):
    name: str
    phone: str = ""
    address: str = ""
    region_id: int
    opening_balance: float = 0

class MeterIn(BaseModel):
    customer_id: int
    serial_number: str
    last_reading: float = Field(default=0, ge=0)

class CommissionRuleIn(BaseModel):
    region_id: int
    employee_id: int
    title: str
    mode: Literal["percentage","liter","fixed"]
    value: float = Field(ge=0)

class CommissionShareIn(BaseModel):
    employee_id: int
    title: str
    mode: Literal["percentage","liter","fixed"]
    value: float = Field(ge=0)

class InvoiceIn(BaseModel):
    client_operation_id: str
    customer_id: int
    meter_id: int
    current_reading: float = Field(ge=0)
    paid: float = Field(default=0, ge=0)
    commission_shares: list[CommissionShareIn] = []
    notes: str = ""

class PaymentIn(BaseModel):
    amount: float = Field(gt=0)
    description: str = "سداد دفعة"

class PayoutIn(BaseModel):
    amount: float = Field(gt=0)
    description: str = "صرف عمولة"
