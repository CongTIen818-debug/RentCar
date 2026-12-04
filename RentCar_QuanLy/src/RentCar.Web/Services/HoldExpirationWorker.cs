using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Hosting;
using RentCar.Infrastructure.Persistence;

namespace RentCar.Web.Services;

///          
                                                                                      
                                                                                                    
                                                                                                             
                                                                                        
                                                                               
              
public sealed class HoldExpirationWorker(
    IServiceScopeFactory scopeFactory,
    IConfiguration configuration,
    ILogger<HoldExpirationWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        var section = configuration.GetSection("HoldCleanup");
        if (!section.GetValue("Enabled", true))
        {
            logger.LogInformation("Tự hủy hợp đồng quá hạn giữ chỗ đang tắt (HoldCleanup:Enabled = false).");
            return;
        }

        var intervalMinutes = Math.Clamp(section.GetValue("IntervalMinutes", 5), 1, 60);
        var systemUserId = Math.Max(1, section.GetValue("SystemUserId", 1));

        try
        {
                                                                
            await Task.Delay(TimeSpan.FromSeconds(15), stoppingToken);

            using var timer = new PeriodicTimer(TimeSpan.FromMinutes(intervalMinutes));
            do
            {
                await RunOnceAsync(systemUserId, stoppingToken);
            }
            while (await timer.WaitForNextTickAsync(stoppingToken));
        }
        catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested)
        {
                                                   
        }
    }

    private async Task RunOnceAsync(int systemUserId, CancellationToken ct)
    {
        try
        {
                                                                                             
            await using var scope = scopeFactory.CreateAsyncScope();
            var db = scope.ServiceProvider.GetRequiredService<AppDbContext>();
            await db.Database.ExecuteSqlInterpolatedAsync(
                $"EXEC dbo.spHuyHopDongQuaHanGiuCho @idNguoiHeThong = {systemUserId};", ct);
        }
        catch (OperationCanceledException) when (ct.IsCancellationRequested)
        {
            throw;
        }
        catch (Exception ex)
        {
                                                                                                            
            logger.LogError(ex, "Không chạy được spHuyHopDongQuaHanGiuCho; sẽ thử lại sau.");
        }
    }
}
