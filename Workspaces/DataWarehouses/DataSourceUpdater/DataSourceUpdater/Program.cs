using System;
using System.Collections.Generic;
using System.Text;
using DataSourceUpdater.SSRS2010;
using System.Web.Services;
using System.Web.Services.Protocols;

namespace DataSourceUpdater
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
                    WriteLog("User is " + System.Net.CredentialCache.DefaultCredentials.ToString());

                    //string dsName = "ReportAux Prod";
                    //string SqlServerName = "aspen\\reporting";
                    //string SSRSServer = "spf-sv-bidevrpt";

                    //Uncomment these for release
                    string dsName = args[0];
                    string SqlServerName = args[1];
                    string SSRSServer = args[2];

                    //Console.WriteLine("http://" + SSRSServer + "/reportserver/reportservice2005.asmx");
                    //Console.WriteLine("http://" + SSRSServer + "/reportserver/reportservice2010.asmx");

                    ReportingService2010 rs = new ReportingService2010();
                    rs.Credentials = System.Net.CredentialCache.DefaultCredentials;
                    rs.Url = "http://" + SSRSServer + "/reportserver/reportservice2010.asmx";

                    //Console.WriteLine(rs.Url);
                    Console.WriteLine("/Reports (Employee PHI Masked)/Data Sources/" + dsName);
                    Console.WriteLine("/Reports (Employee PHI Visible)/Data Sources/" + dsName);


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
                    WriteLog(ex.Message);
                    throw (new Exception("Soap Exception: " + ex.Message));
                }
                catch (Exception ex)
                {
                    //Consider Adding file logging here
                    WriteLog(ex.Message);
                    throw (new Exception("Exception: " + ex.Message));
                }

                //Console.WriteLine("Press any button to continue...");
                //Console.Read();

            }
            else
            {
                WriteLog("Invalid Number of Parameters");
                Console.WriteLine("Invalid Number of Parameters");
                throw (new Exception("Invalid Number of Paramters"));
            }
        }

        static private void WriteLog(string Message)
        {
            string filename = "Error_" + DateTime.Now.ToString("M-d-yyyy") + ".log";
            System.IO.FileStream fs;
            if (!System.IO.File.Exists(filename))
            {
                fs = System.IO.File.Create(filename);
            }
            else
            {
                fs = System.IO.File.Open(filename, System.IO.FileMode.Append);
            }

            System.IO.StreamWriter writer = new System.IO.StreamWriter(fs);

            writer.WriteLine(DateTime.Now.ToString() + ": " + Message);

            writer.Flush();
            writer.Close();
            fs.Close();
        }
    }
}
