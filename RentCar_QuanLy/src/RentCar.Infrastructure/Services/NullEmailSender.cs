using RentCar.Application.Abstractions;

namespace RentCar.Infrastructure.Services;

///          
                                                                                                      
                                                                                                              
              
public sealed class NullEmailSender : IEmailSender
{
    public bool IsSimulated => true;

    public Task<bool> SendAsync(string toEmail, string subject, string body, CancellationToken ct = default) =>
        Task.FromResult(true);
}
