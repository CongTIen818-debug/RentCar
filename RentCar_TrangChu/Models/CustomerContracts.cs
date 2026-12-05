                                                                  
using System.Globalization;
using RentCar.Domain.Common;
using RentCar.Domain.Entities;
using RentCar.Domain.Enums;
using RentCar.Domain.Rules;
using RentCar.Application.Rentals;

namespace RentCar.Models;

public static class CustomerContractDisplay
{
    public static string Money(decimal amount) => amount.ToString("N0", CultureInfo.GetCultureInfo("vi-VN")) + " ₫";
                                                                                                   
    public static string When(DateTime date) => date.ToString("dd/MM/yyyy HH:mm", CultureInfo.GetCultureInfo("vi-VN"));
    public static string Label(ContractStatus status) => status switch
    {
        ContractStatus.PendingConfirmation => "Chờ xác nhận", ContractStatus.Confirmed => "Đã xác nhận",
        ContractStatus.Active => "Đang thuê", ContractStatus.Completed => "Hoàn thành", ContractStatus.Cancelled => "Đã hủy", _ => "Chưa xác định"
    };
    public static string Tone(ContractStatus status) => status switch
    { ContractStatus.PendingConfirmation => "pending", ContractStatus.Active => "active", ContractStatus.Cancelled => "cancelled", _ => "approved" };
    public static string PaymentLabel(PaymentType type) => type switch
    { PaymentType.Deposit => "Thu cọc", PaymentType.Rent => "Tiền thuê", PaymentType.Surcharge => "Phụ phí", PaymentType.DepositRefund => "Hoàn cọc", PaymentType.Forfeit => "Giữ cọc / phí hủy", _ => "Giao dịch" };

                                                                                 
    public static string MaskIdCard(string? idCard)
    {
        if (string.IsNullOrWhiteSpace(idCard)) return "—";
        var s = idCard.Trim();
        return s.Length <= 4 ? s : new string('*', s.Length - 4) + s[^4..];
    }

    public static string MoneyInWords(decimal amount)
    {
        var n = (long)Math.Round(Math.Abs(amount), 0, MidpointRounding.AwayFromZero);
        if (n == 0) return "Không đồng";

        string[] digits = ["không", "một", "hai", "ba", "bốn", "năm", "sáu", "bảy", "tám", "chín"];
        string[] scales = ["", "nghìn", "triệu", "tỷ", "nghìn tỷ", "triệu tỷ"];

        var groups = new List<int>();
        while (n > 0)
        {
            groups.Add((int)(n % 1000));
            n /= 1000;
        }

        var parts = new List<string>();
        for (var i = groups.Count - 1; i >= 0; i--)
        {
            var g = groups[i];
            if (g == 0) continue;

            var hundred = g / 100;
            var ten = (g % 100) / 10;
            var unit = g % 10;
            var isLeading = i == groups.Count - 1;
            var chunk = new List<string>();

            if (hundred > 0 || !isLeading)
                chunk.Add(digits[hundred] + " trăm");

            if (ten > 1)
            {
                chunk.Add(digits[ten] + " mươi");
                if (unit == 1) chunk.Add("mốt");
                else if (unit == 5) chunk.Add("lăm");
                else if (unit > 0) chunk.Add(digits[unit]);
            }
            else if (ten == 1)
            {
                chunk.Add("mười");
                if (unit == 5) chunk.Add("lăm");
                else if (unit > 0) chunk.Add(digits[unit]);
            }
            else if (unit > 0)
            {
                if (hundred > 0 || !isLeading) chunk.Add("linh");
                chunk.Add(digits[unit]);
            }

            if (!string.IsNullOrEmpty(scales[i]))
                chunk.Add(scales[i]);

            parts.Add(string.Join(" ", chunk));
        }

        var text = string.Join(" ", parts) + " đồng";
        return char.ToUpper(text[0], CultureInfo.GetCultureInfo("vi-VN")) + text[1..];
    }
      
}

                                                                                                        
                                                                                                         
public sealed class CustomerContractMoney(RentalContract contract)
{
    private decimal Sum(PaymentType type) => contract.Payments.Where(p => p.StatusCode == 1 && p.Type == type).Sum(p => p.Amount);
    public decimal DepositPaid => Sum(PaymentType.Deposit);
    public decimal DepositRequired => contract.DepositAmount;
    public decimal DepositMissing => Math.Max(0, DepositRequired - DepositPaid);
    public decimal RentPaid => Sum(PaymentType.Rent) + Sum(PaymentType.Surcharge);
    public decimal ExtraCharges => contract.Handover?.ExtraCharges ?? 0;
    public decimal OutstandingRent => SettlementRules.Balance(contract).OutstandingRent;
    public decimal Retained => Sum(PaymentType.Forfeit);
    public decimal RefundPaid => Sum(PaymentType.DepositRefund);
    public decimal DepositHeld => Math.Max(0, DepositPaid - Retained - RefundPaid);
    public bool CanSettleRefund => contract.Status == ContractStatus.Cancelled || contract.Handover?.ReturnedAt is not null;
    public decimal RefundOutstanding => CanSettleRefund ? DepositHeld : 0;
}
public sealed record CustomerContractCard(RentalContract Contract)
{
    public CustomerContractMoney Money => new(Contract);
    public bool Overdue => Contract.Status == ContractStatus.Active && Contract.EndAt <= VietnamTime.Now && Contract.Handover?.ReturnedAt is null;
}
public sealed record CustomerContractCount(ContractStatus Status, int Count);
public sealed record CustomerContractsPage(IReadOnlyList<CustomerContractCard> Items, IReadOnlyList<CustomerContractCount> Counts,
    int Total, int Page, int Pages, ContractStatus? Status, string? Query, string? Error = null);
public sealed record CustomerContractDetails(RentalContract Contract)
{
    public CustomerContractMoney Money => new(Contract);
}
public sealed record CustomerDepositReceipt(RentalContract Contract, IReadOnlyList<DepositReceiptLine> Lines);
