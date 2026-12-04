using RentCar.Domain.Common;
using RentCar.Domain.Entities;
using RentCar.Domain.Enums;
using RentCar.Domain.Pricing;
using RentCar.Domain.Rules;
using Xunit;

namespace RentCar.Tests;

///          
                                                                                                     
                                                                         
                                                                                         
              
public class BoundaryTests
{
    private const decimal Daily = 800_000m;
    private const decimal Weekly = 4_800_000m;
    private static readonly DateTime T0 = new(2026, 12, 1, 9, 0, 0);

                                                    

    [Fact]                                                   
    public void Cancel_ExactlyFortyEightHoursBefore_RefundsFullDeposit()
    {
        var s = PricingCalculator.SettleDeposit(CancellationKind.CustomerCancel, T0.AddHours(-48), T0, 1_000_000m);
        Assert.Equal(1_000_000m, s.Refund);
        Assert.Equal(0m, s.Retained);
    }

    [Fact]                                           
    public void Cancel_FortySevenHoursFiftyNineMinutesBefore_RetainsThirtyPercent()
    {
        var s = PricingCalculator.SettleDeposit(CancellationKind.CustomerCancel,
            T0.AddHours(-48).AddMinutes(1), T0, 1_000_000m);
        Assert.Equal(700_000m, s.Refund);
        Assert.Equal(300_000m, s.Retained);
    }

    [Fact]                                                             
    public void NoShow_RetainsWholeDeposit()
    {
        var s = PricingCalculator.SettleDeposit(CancellationKind.NoShow, T0.AddHours(-72), T0, 1_000_000m);
        Assert.Equal(0m, s.Refund);
        Assert.Equal(1_000_000m, s.Retained);
    }

    [Fact]                                               
    public void CompanyCancelled_RefundsWholeDeposit_EvenWithinTwoDays()
    {
        var s = PricingCalculator.SettleDeposit(CancellationKind.CompanyCancelled, T0.AddHours(-1), T0, 1_000_000m);
        Assert.Equal(1_000_000m, s.Refund);
        Assert.Equal(0m, s.Retained);
    }

                                                          

    [Fact]                         
    public void CountDays_ExactlyTwentyFourHours_IsOneDay()
    {
        Assert.Equal(1, PricingCalculator.CountDays(T0, T0.AddHours(24)));
    }

    [Fact]                                 
    public void CountDays_TwentyFourHoursOneMinute_IsTwoDays()
    {
        Assert.Equal(2, PricingCalculator.CountDays(T0, T0.AddHours(24).AddMinutes(1)));
    }

    [Fact]                    
    public void CountDays_FourHours_IsOneDay()
    {
        Assert.Equal(1, PricingCalculator.CountDays(T0, T0.AddHours(4)));
    }

    [Fact]                                                        
    public void Quote_SevenDays_UsesWeeklyRateOnly()
    {
        var q = PricingCalculator.Quote(T0, T0.AddDays(7), Daily, Weekly);
        Assert.Equal(7, q.DayCount);
        Assert.Equal(1, q.WeekCount);
        Assert.Equal(Weekly, q.Gross);
    }

    [Fact]                           
    public void Quote_EightDays_IsOneWeekPlusOneDay()
    {
        var q = PricingCalculator.Quote(T0, T0.AddDays(8), Daily, Weekly);
        Assert.Equal(Weekly + Daily, q.Gross);
    }

    [Fact]                                
    public void Window_ExactlyFourHours_IsAccepted()
    {
        Assert.Null(Record.Exception(() => BookingRules.ValidateWindow(T0, T0.AddHours(4))));
    }

    [Fact]                                  
    public void Window_ExactlyThirtyDays_IsAccepted()
    {
        Assert.Null(Record.Exception(() => BookingRules.ValidateWindow(T0, T0.AddDays(30))));
    }

                                                              

    [Fact]                                       
    public void LateReturn_ExactlyGraceMinutes_HasNoCharge()
    {
        Assert.Equal(0m, PricingCalculator.LateReturnCharge(T0, T0.AddMinutes(120), Daily));
    }

    [Fact]                                  
    public void LateReturn_OneMinuteAfterGrace_ChargesOneDay()
    {
        Assert.Equal(Daily, PricingCalculator.LateReturnCharge(T0, T0.AddMinutes(121), Daily));
    }

    [Fact]                                      
    public void LateReturn_TwentyFourHoursAfterGrace_ChargesOneDay()
    {
        Assert.Equal(Daily, PricingCalculator.LateReturnCharge(T0, T0.AddMinutes(120 + 1440), Daily));
    }

    [Fact]                                      
    public void LateReturn_OneMinuteBeyondOneDayAfterGrace_ChargesTwoDays()
    {
        Assert.Equal(2 * Daily, PricingCalculator.LateReturnCharge(T0, T0.AddMinutes(120 + 1441), Daily));
    }

                                                                             

    [Fact]                                                
    public void Mileage_ExactlyAllowance_HasNoCharge()
    {
        Assert.Equal(0m, PricingCalculator.MileageCharge(600, 3));
    }

    [Fact]                                     
    public void Mileage_OneKmOverAllowance_ChargesOneKmRate()
    {
        Assert.Equal(5_000m, PricingCalculator.MileageCharge(601, 3));
    }

                                                                                     

    private static RentalContract BuildContract() => new()
    {
        StartAt = T0,
        EndAt = T0.AddDays(2),
        DepositAmount = 1_000_000m,
        Customer = new User
        {
            FullName = "Nguyễn Văn A",
            Email = "a@example.com",
            Phone = "0912345678",
            IdNumber = "012345678901",
            BirthDate = new DateOnly(2000, 1, 1),
            DriverLicense = new DriverLicense { LicenseClass = "B", ExpiryDate = new DateOnly(2030, 12, 31) }
        },
        Lines = [new ContractLine
        {
            Vehicle = new Vehicle
            {
                Status = VehicleStatus.Ready,
                VehicleType = new VehicleType { MinLicenseClass = "B" }
            }
        }]
    };

    [Fact]                                   
    public void Confirmation_AllChecksPass_WhenNoClashAndDepositPaid()
    {
        var checks = ConfirmationRules.Evaluate(BuildContract(), depositPaid: 1_000_000m, hasClash: false);
        Assert.True(ConfirmationRules.CanConfirm(checks));
    }

    [Fact]                                                            
    public void Confirmation_Clash_BlocksConfirmation()
    {
        var checks = ConfirmationRules.Evaluate(BuildContract(), depositPaid: 1_000_000m, hasClash: true);
        Assert.False(ConfirmationRules.CanConfirm(checks));
        Assert.Contains(checks, c => c.Label.Contains("chồng lịch") && !c.Passed);
    }

    [Fact]                                               
    public void Confirmation_DepositBelowRequired_BlocksConfirmation()
    {
        var checks = ConfirmationRules.Evaluate(BuildContract(), depositPaid: 999_999m, hasClash: false);
        Assert.False(ConfirmationRules.CanConfirm(checks));
    }

    [Fact]                                                          
    public void Confirmation_LicenseExpiresBeforeReturn_BlocksConfirmation()
    {
        var contract = BuildContract();
        contract.Customer.DriverLicense!.ExpiryDate = new DateOnly(2026, 12, 2);                       
        var checks = ConfirmationRules.Evaluate(contract, depositPaid: 1_000_000m, hasClash: false);
        Assert.False(checks.Single(c => c.Label.Contains("GPLX")).Passed);
    }
}
