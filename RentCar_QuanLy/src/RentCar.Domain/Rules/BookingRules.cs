using RentCar.Domain.Common;

namespace RentCar.Domain.Rules;

///                                                                        
public static class BookingRules
{
    public const int MinAge = 21;                         
    public const int MinRentalHours = 4;                  
    public const int MaxRentalDays = 30;                  
    public const int HoldHours = 24;                      
    public const int NoShowHours = 4;                        
    public const int CancelFreeHours = 48;                
    public const int LateGraceMinutes = 120;                    
    public const int KmPerDayAllowance = 200;                   
    public const decimal KmUnitPrice = 5000m;                   

    ///                                                                                       
    private static readonly string[] LicenseRank = ["B", "C", "D", "E"];
    ///                                                              
    public static IReadOnlyList<string> LicenseClasses => LicenseRank;

    ///                                                                                 
    public static bool IsOldEnough(DateOnly birthDate, DateTime atTime)
    {
        var at = DateOnly.FromDateTime(atTime);
        var age = at.Year - birthDate.Year;
        if (birthDate > at.AddYears(-age)) age--;
        return age >= MinAge;
    }

    ///                                                                                            
    public static bool LicenseCovers(string licenseClass, string requiredClass, DateOnly expiry, DateTime endAt)
    {
        var have = Array.IndexOf(LicenseRank, licenseClass.Trim().ToUpperInvariant());
        var need = Array.IndexOf(LicenseRank, requiredClass.Trim().ToUpperInvariant());
        return have >= 0 && need >= 0 && have >= need && expiry >= DateOnly.FromDateTime(endAt);
    }

    ///                                                                        
    public static void ValidateWindow(DateTime startAt, DateTime endAt)
    {
        if (endAt <= startAt)
            throw new DomainException("Thời điểm trả xe phải sau thời điểm nhận xe (BR-02).");
        if ((endAt - startAt).TotalMinutes < MinRentalHours * 60)
            throw new DomainException($"Thời gian thuê tối thiểu là {MinRentalHours} giờ (BR-12).");
        if (endAt > startAt.AddDays(MaxRentalDays))
            throw new DomainException($"Thời gian thuê tối đa là {MaxRentalDays} ngày (BR-12).");
    }
}
