using kCura.Agent;
using Relativity.API;
using System;
using System.Net;
using System.Runtime.InteropServices;

namespace SampleRap.Agents
{
	[kCura.Agent.CustomAttributes.Name("Sample RAP Agent")]
	[Guid("B4872BC0-B2D8-469A-B5E6-A031DE5EF479")]
	public class SampleRapAgent : AgentBase
	{
		/// <summary>
		/// Runs the agent verifier code
		/// </summary>
		public override void Execute()
		{
			IAPILog logger = Helper.GetLoggerFactory().GetLogger();

			try
			{
				// Update Security Protocol
				ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;


				string message = "This is the Sample Rap Agent";

				RaiseMessage(message, 10);
			}
			catch (Exception ex)
			{
				//Your Agent caught an exception
				logger.LogError(ex, "There was an exception in the Sample Rap Agent");
				RaiseError(ex.Message, ex.Message);
			}
		}

		/// <summary>
		/// Returns the name of agent
		/// </summary>
		public override string Name
		{
			get
			{
				return "Sample Rap Agent";
			}
		}
	}
}
