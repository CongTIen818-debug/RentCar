namespace RentCar.Domain.Enums;

///                                                                                                  
public enum VehicleStatus
{
    Ready = 1,
    PendingInspection = 2,
    Maintenance = 3,
    Retired = 4
}

///                                            
public enum RentalRequestStatus
{
    Pending = 1,
    ConvertedToContract = 2,
    Cancelled = 3
}

///                                                                                                           
public enum ContractStatus
{
    PendingConfirmation = 0,
    Confirmed = 1,
    Active = 2,
    Completed = 3,
    Cancelled = 4
}

///                                                         
public enum PaymentType
{
    Deposit = 1,
    Rent = 2,
    Surcharge = 3,
    DepositRefund = 4,
    Forfeit = 5
}

///                                                                                              
public enum HandoverImageKind
{
    Delivery = 1,
    Return = 2
}

///                                                                                       
public static class PaymentMethods
{
    public static readonly string[] All = ["Tiền mặt", "Chuyển khoản", "Cổng thử nghiệm"];

    public static bool IsAllowed(string? method) => method is null || All.Contains(method);
}

///                                                                    
public static class RoleCodes
{
    public const string Admin = "ADMIN";
    public const string Sales = "KINHDOANH";
    public const string Handover = "GIAONHAN";
    public const string Accounting = "KETOAN";
    public const string Customer = "KHACHHANG";
}
