using Microsoft.EntityFrameworkCore;
using RentCar.Application.Abstractions;
using RentCar.Domain.Enums;

namespace RentCar.Application.Dashboard;

///                                                                       
public sealed record KpiValue(decimal Current, decimal Previous)
{
    ///                                                                                    
    public decimal? GrowthPercent => Previous == 0 ? null : Math.Round((Current - Previous) / Previous * 100m, 1);
}

///                                                          
public sealed record DailyRevenue(DateOnly Day, decimal Amount);

///                                                                                                
public sealed record DashboardSnapshot(KpiValue Rentals, KpiValue Revenue, KpiValue NetRevenue, IReadOnlyList<DailyRevenue> Daily);

///          
                                                       
                                                                                                      
                                                                     
              
public sealed class DashboardService(IAppDbContext db)
{
    private const int PeriodDays = 30;
    private const int ChartDays = 14;

    public async Task<DashboardSnapshot> GetAsync(DateTime now, CancellationToken ct = default)
    {
        var today = DateOnly.FromDateTime(now);
        var currentStart = today.AddDays(-(PeriodDays - 1)).ToDateTime(TimeOnly.MinValue);
        var currentEnd = currentStart.AddDays(PeriodDays);
        var previousStart = currentStart.AddDays(-PeriodDays);

        var rentals = await db.Contracts.AsNoTracking()
            .Where(c => c.CreatedAt >= previousStart && c.Status != ContractStatus.Cancelled)
            .Select(c => c.CreatedAt)
            .ToListAsync(ct);

        var payments = await db.Payments.AsNoTracking()
            .Where(p => p.PaidAt >= previousStart && p.StatusCode == 1)
            .Select(p => new { p.PaidAt, p.Type, p.Amount })
            .ToListAsync(ct);

        static bool IsRevenue(PaymentType t) => t is PaymentType.Rent or PaymentType.Surcharge or PaymentType.Forfeit;

        decimal Revenue(DateTime from, DateTime to) =>
            payments.Where(p => p.PaidAt >= from && p.PaidAt < to && IsRevenue(p.Type)).Sum(p => p.Amount);

        decimal Refund(DateTime from, DateTime to) =>
            payments.Where(p => p.PaidAt >= from && p.PaidAt < to && p.Type == PaymentType.DepositRefund).Sum(p => p.Amount);

        var revenueNow = Revenue(currentStart, currentEnd);
        var revenuePrev = Revenue(previousStart, currentStart);
        var refundNow = Refund(currentStart, currentEnd);
        var refundPrev = Refund(previousStart, currentStart);

        var rentalsNow = rentals.Count(d => d >= currentStart);
        var rentalsPrev = rentals.Count - rentalsNow;

        var daily = new List<DailyRevenue>(ChartDays);
        for (var i = ChartDays - 1; i >= 0; i--)
        {
            var day = today.AddDays(-i);
            var from = day.ToDateTime(TimeOnly.MinValue);
            daily.Add(new DailyRevenue(day, Revenue(from, from.AddDays(1))));
        }

        return new DashboardSnapshot(
            new KpiValue(rentalsNow, rentalsPrev),
            new KpiValue(revenueNow, revenuePrev),
            new KpiValue(revenueNow - refundNow, revenuePrev - refundPrev),
            daily);
    }
}
