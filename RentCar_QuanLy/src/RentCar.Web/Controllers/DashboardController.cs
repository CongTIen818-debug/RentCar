using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using RentCar.Application.Dashboard;
using RentCar.Domain.Common;
using RentCar.Domain.Enums;

namespace RentCar.Web.Controllers;

///                                                                                      
[Authorize(Roles = RoleCodes.Admin)]
public sealed class DashboardController(DashboardService dashboard) : Controller
{
    [HttpGet]
    public async Task<IActionResult> Index(CancellationToken ct) =>
        View(await dashboard.GetAsync(VietnamTime.Now, ct));
}
