using System;
using System.Collections.Generic;
using System.Text;
using SSRSDataSourceUpdater.SSRS2005;
using System.Web.Services.Protocols;

namespace SSRSDataSourceUpdater
{
    class Program
    {
        static void Main(string[] args)
        {
            //Comment these for release

            if (args.Length == 3)
            {

                try
                {
                    string dsName = "ReportAux Prod";
                    string SqlServerName = "aspen\\reporting";
                    string SSRSServer = "spf-sv-bidevrpt";

                    ////Uncomment these for release
                    //string SSRSServer = args[0];
                    //string dsName = args[1];
                    //string SqlServerName = args[2];

                    ReportingService2005 rs = new ReportingService2005();
                    rs.Credentials = System.Net.CredentialCache.DefaultCredentials;
                    rs.Url = "http://" + SSRSServer + "/reportserver/reportservice2005.asmx";

                    //Console.WriteLine(rs.Url);

                    DataSourceDefinition definitionMasked = rs.GetDataSourceContents("/Reports (Employee PHI Masked)/Data Sources/" + dsName);
                    DataSourceDefinition definitionVisible = rs.GetDataSourceContents("/Reports (Employee PHI Visible)/Data Sources/" + dsName);
                    //figure out a good way to modify the connection string without changing the catalog without changing the initial catalog
                    //currently will change the initial catalog to ReportAux regardless of whether you are modifying a reportaux datasource
                    definitionMasked.ConnectString = "data source=" + SqlServerName + ";initial catalog=ReportAux";
                    definitionVisible.ConnectString = "data source=" + SqlServerName + ";initial catalog=ReportAux";
                    definitionMasked.UserName = "pacificsource\\PSReports";
                    definitionMasked.Password = "J4nuary!08";
                    definitionMasked.WindowsCredentials = true;
                    definitionVisible.UserName = "pacificsource\\PSReportsPHI";
                    definitionVisible.Password = "N0vember!08";
                    definitionVisible.WindowsCredentials = true;

                    rs.SetDataSourceContents("/Reports (Employee PHI Masked)/Data Sources/" + dsName, definitionMasked);
                    rs.SetDataSourceContents("/Reports (Employee PHI Visible)/Data Sources/" + dsName, definitionVisible);

                }
                catch (SoapException ex)
                {
                    //Consider Adding file logging here
                    Console.WriteLine(ex.Detail.OuterXml);
                }

                //Console.WriteLine("Press any button to continue...");
                //Console.Read();

            }
            else
            {
                Console.WriteLine("Invalid Number of Paramters");
            }
        }
    }
}
