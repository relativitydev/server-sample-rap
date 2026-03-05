using System;
using System.Web.Mvc;
using Relativity.API;

namespace SuccessfulRAPBuild.CustomPage.Controllers
{
	public class HomeController : Controller
	{
		// GET: Home
		public ActionResult Index()
		{
			ICPHelper customPageHelper = Relativity.CustomPages.ConnectionHelper.Helper();
			IAPILog logger = customPageHelper.GetLoggerFactory().GetLogger();

			logger.LogInformation("Starting CustomPage.HomeController.Index");

			try
			{
				logger.LogInformation("Running Verifiers for Custom Page runtime components");

				logger.LogInformation("Finishing CustomPage.HomeController.Index");
			}
			catch (Exception ex)
			{
				//Your custom page caught an exception
				logger.LogError(ex, "There was an exception in the Custom Page.");
			}

			return View();
		}
	}
}
