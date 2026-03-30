using kCura.EventHandler;
using System.Runtime.InteropServices;

namespace SampleRap.EventHandlers
{
	[kCura.EventHandler.CustomAttributes.RunOnce(false)]
	[kCura.EventHandler.CustomAttributes.RunTarget(kCura.EventHandler.Helper.RunTargets.Workspace)]
	[kCura.EventHandler.CustomAttributes.Description("Sample Rap Post-Install EventHandler")]
	[Guid("0ED91288-9112-41D5-9192-F9BB1FA1AF90")]
	public class SampleRapPostInstallEventHandler : kCura.EventHandler.PostInstallEventHandler
	{
		public override Response Execute()
		{
			// Construct a response object with default values.
			Response retVal = new Response
			{
				Success = true,
				Message = string.Empty
			};

			// workaround
			var logger = Relativity.Logging.Log.Logger;


			logger.LogInformation(
				"PostInstallEventHandler: Starting");


			logger.LogInformation(
				"PostInstallEventHandler: Finished");


			return retVal;
		}
	}
}
