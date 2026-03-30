using Relativity.Telemetry.APM;
using System.Threading.Tasks;

namespace SampleRap.Services
{
	public class SampleRapService : ISampleRapService
	{
		private readonly Relativity.API.IHelper _helper;
		private readonly Relativity.Logging.ILog _logger;

		public SampleRapService(Relativity.API.IHelper helper, Relativity.Logging.ILog logger)
		{
			_helper = helper;
			_logger = logger;
		}

		public Task<bool> IsAlive()
		{
			return Task.FromResult(true);
		}

		public async Task<HealthCheckOperationResult> PassHealthCheckAsync()
		{
			return await Task.FromResult(RunHealthCheck(new HealthyPlatformRuntimeHealthCheck()));
		}

		private HealthCheckOperationResult RunHealthCheck(IHealthCheck healthCheck)
		{
			HealthCheckOperationResult result = healthCheck.CheckHealth();
			IHealthMeasure healthMeasure = Relativity.Telemetry.APM.Client.APMClient.HealthCheckOperation("PlatformRuntimeRAPStatus", () => result);
			healthMeasure.Write();

			return result;
		}


		#region IDisposable Support
		private bool disposedValue = false;

		protected virtual void Dispose(bool disposing)
		{
			if (!disposedValue)
			{
				if (disposing)
				{
				}

				disposedValue = true;
			}
		}

		public void Dispose()
		{
			Dispose(true);
		}
		#endregion
	}
}
