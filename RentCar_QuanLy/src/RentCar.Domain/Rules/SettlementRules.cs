using RentCar.Domain.Common;
using RentCar.Domain.Entities;
using RentCar.Domain.Enums;
using RentCar.Domain.Pricing;

namespace RentCar.Domain.Rules;

///                                                                                                  
public sealed record ReturnCharges(decimal Late, decimal Mileage, decimal Damage)
{
    public decimal Total => Late + Mileage + Damage;
}

///                                                                                                              
public sealed record ContractBalance(decimal RentDue, decimal RentPaid, decimal RefundDue, decimal RefundPaid)
{
    public decimal OutstandingRent => Math.Max(0, RentDue - RentPaid);
    public decimal OutstandingRefund => Math.Max(0, RefundDue - RefundPaid);

    ///                                                                                         
    public bool IsSettled => OutstandingRent == 0 && OutstandingRefund == 0;
}

///                                                                                                    
public static class SettlementRules
{
    ///          
                                                                                                                            
                  
    public static ReturnCharges CalculateReturnCharges(DateTime plannedEnd, DateTime returnedAt, decimal dailyRate,
        int dayCount, int drivenKm, decimal damageCharge,
        int graceMinutes = BookingRules.LateGraceMinutes,
        int kmPerDay = BookingRules.KmPerDayAllowance,
        decimal pricePerKm = BookingRules.KmUnitPrice)
    {
        if (damageCharge < 0)
            throw new DomainException("Chi phí hư hỏng không được âm (BR-02).");

        return new ReturnCharges(
            PricingCalculator.LateReturnCharge(plannedEnd, returnedAt, dailyRate, graceMinutes),
            PricingCalculator.MileageCharge(drivenKm, dayCount, kmPerDay, pricePerKm),
            damageCharge);
    }

    ///          
                                                                              
                                                            
                  
    public static ContractBalance Balance(RentalContract contract)
    {
        var valid = contract.Payments.Where(p => p.StatusCode == 1).ToList();
        decimal Sum(params PaymentType[] types) => valid.Where(p => types.Contains(p.Type)).Sum(p => p.Amount);

        var extra = contract.Handover?.ExtraCharges ?? 0m;
        var rentDue = contract.Status == ContractStatus.Cancelled ? 0m : contract.TotalPayable + extra;
        var refundDue = Math.Max(0m, contract.DepositAmount - Sum(PaymentType.Forfeit));

        return new ContractBalance(
            rentDue,
            Sum(PaymentType.Rent, PaymentType.Surcharge),
            refundDue,
            Sum(PaymentType.DepositRefund));
    }
}
