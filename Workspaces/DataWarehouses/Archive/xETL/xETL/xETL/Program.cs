using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.IO;
using System.Collections;

using cognosdotnet_2_0;

namespace xETL
{
    class Program
    {
        c8ConnectionHolder c8conn;

        protected class CreateLogFiles
        {
            private string sLogFormat;
            private string sErrorTime;

            public CreateLogFiles()
            {
                //sLogFormat used to create log files format :
                // dd/mm/yyyy hh:mm:ss AM/PM ==> Log Message
                sLogFormat = DateTime.Now.ToShortDateString().ToString() + " " + DateTime.Now.ToLongTimeString().ToString() + " ==> ";

                //this variable used to create log filename format "
                //for example filename : ErrorLogYYYYMMDD
                string sYear = DateTime.Now.Year.ToString();
                string sMonth = DateTime.Now.Month.ToString();
                string sDay = DateTime.Now.Day.ToString();
                sErrorTime = sYear + sMonth + sDay;
            }

            public void ErrorLog(string sPathName, string sErrMsg)
            {
                StreamWriter sw = new StreamWriter(sPathName, true);
                sw.WriteLine(sLogFormat + sErrMsg);
                sw.Flush();
                sw.Close();
            }
        }

        protected class CredentialException : Exception
        {
            public CredentialException() { }
            public CredentialException(String message) : base(message) { }
        }

        protected class c8ConnectionHolder
        {
            public contentManagerService1 c8CMS;
            public reportService1 c8RS;
            public dispatcher1 c8DS;
            protected String c8URL = "";
            protected String uid = "";
            protected String pwd = "";
            protected String ns = "";

            public c8ConnectionHolder(String u, String p, String n, String url)
            {
                StringBuilder credentialXML = new StringBuilder();
                try
                {
                    uid = u;
                    pwd = p;
                    ns = n;
                    c8URL = url;

                    c8RS = new reportService1();
                    c8CMS = new contentManagerService1();
                    c8DS = new dispatcher1();

                    c8CMS.Url = c8URL;
                    c8RS.Url = c8URL;
                    c8DS.Url = c8URL;


                    credentialXML.Append("<credential>");
                    credentialXML.Append("<namespace>").Append(ns).Append("</namespace>");
                    credentialXML.Append("<username>").Append(uid).Append("</username>");
                    credentialXML.Append("<password>").Append(pwd).Append("</password>");
                    credentialXML.Append("</credential>");

                    String encodedCredentials = credentialXML.ToString();
                    xmlEncodedXML xmlCredentials = new xmlEncodedXML();
                    xmlCredentials.Value = encodedCredentials;

                    c8CMS.logon(xmlCredentials, null);

                    if (c8RS.biBusHeaderValue == null)
                    {
                        c8RS.biBusHeaderValue = c8CMS.biBusHeaderValue;
                    }

                    if (c8DS.biBusHeaderValue == null)
                    {
                        c8DS.biBusHeaderValue = c8CMS.biBusHeaderValue;
                    }

                }
                catch (Exception ex)
                {
                    throw new CredentialException(ex.Message + Environment.NewLine + credentialXML.ToString());
                }
            }
        }

        public void StartService(string serviceName, string machineName)
        {
            Console.WriteLine("Starting service " + serviceName + " on computer named " + machineName + "...");
            System.ServiceProcess.ServiceController sc = new System.ServiceProcess.ServiceController(serviceName, machineName);
            try
            {

                TimeSpan timeout = TimeSpan.FromMilliseconds(200000);
                sc.Start();
                sc.WaitForStatus(System.ServiceProcess.ServiceControllerStatus.Running, timeout);
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public void CognosService(string strDSSP, bool doStart)
        {
            searchPathSingleObject sPMO = new searchPathSingleObject();
            sPMO.Value = strDSSP;

            if (doStart)
            {
                Console.WriteLine("Turning on Agent Service..." + strDSSP);
                c8conn.c8DS.startService(sPMO);
            }
            else
            {
                Console.WriteLine("Turning off Agent Service..." + strDSSP);
                c8conn.c8DS.stopService(sPMO, true);
            }

        }

        public string[] checkArgs(string[] args)
        {
            if (args.Length >= 3)
            {
                string[] nuArgs = new string[3];
                for (int counter = 0; counter < 3; counter++)
                {
                    if (counter < args.Length)
                    {
                        nuArgs[counter] = args[counter];
                    }
                    else
                    {
                        nuArgs[counter] = "";
                    }
                }
                return nuArgs;
            }
            else
            {
                string[] nuArgs = new string[3];
                nuArgs[0] = args[0];
                nuArgs[1] = "cognos_service";
                nuArgs[2] = "MQrt89%mLP";
                return nuArgs;
            }
        }

        public bool logon(string[] args, string endpoint)
        {
            try
            {
                c8conn = new c8ConnectionHolder(args[1], args[2], "PacificSourceAD", endpoint);
            }
            catch (CredentialException ex)
            {
                CreateLogFiles Err = new CreateLogFiles();
                Err.ErrorLog("log.txt", ex.Message + Environment.NewLine);
                Err.ErrorLog("log.txt", ex.StackTrace + Environment.NewLine);
                //Err.ErrorLog("log.txt", "User/Password:" + args[1] + "/" + args[2] + Environment.NewLine);
                Console.WriteLine(ex.Message);
            }
            return true;
        }

        public ArrayList BuildConnectionList(String strDSSP)
        {
            ArrayList retArrayList = new ArrayList();

            propEnum[] props = new propEnum[] { propEnum.defaultName, propEnum.connectionString, propEnum.searchPath };
            try
            {
                searchPathMultipleObject sPMO = new searchPathMultipleObject();
                sPMO.Value = strDSSP;

                baseClass[] bc = c8conn.c8CMS.query(sPMO, props, new sort[] { }, new queryOptions());
                //Console.WriteLine(" " + bc.Length);

                string[] connlist = new string[8];
                connlist[0] = "HPXR All Data";
                connlist[1] = "HPXR DRAD";
                connlist[2] = "HPXR PS Production";
                connlist[3] = "HPXR SBA Production";
                connlist[4] = "HPXR SBA Production – Exclude External Check";
                connlist[5] = "HPXR Production - All Data";
                connlist[6] = "HPXR Production - PS Data Only";
                connlist[7] = "HPXR Production - SBA Exclude External Checks";

                if (bc.Length > 0)
                {
                    for (int i = 0; i < bc.Length; i++)
                    {
                        dataSourceConnection dc = (dataSourceConnection)bc[i];

                        foreach (string str in connlist)
                        {
                            if (bc[i].defaultName.value.Equals(str))
                            {
                                string[] element = new string[3];
                                element[0] = bc[i].defaultName.value;
                                element[1] = bc[i].searchPath.value;
                                element[2] = dc.connectionString.value;
                                retArrayList.Add(element);
                                Console.WriteLine(" ");
                                Console.WriteLine("Conns: ");
                                Console.WriteLine(element[0]);
                                Console.WriteLine(element[1]);
                                Console.WriteLine(element[2]);
                                Console.WriteLine(" ");
                            }
                        }
                    }
                }
            }
            catch (Exception ex)
            {
                throw new Exception(ex.Message);
            }

            return retArrayList;
        }

        public void changeDBConn(String strDSSP, String strNewConn)
        {
            propEnum[] props = new propEnum[] { propEnum.defaultName, propEnum.connectionString, propEnum.searchPath };
            try
            {
                searchPathMultipleObject sPMO = new searchPathMultipleObject();
                sPMO.Value = strDSSP;
                baseClass[] bc = c8conn.c8CMS.query(sPMO, props, new sort[] { }, new queryOptions());

                if (bc != null && bc.Length > 0)
                {
                    Console.WriteLine("You have selected the following DataSource: ");
                    Console.WriteLine(bc[0].defaultName.value);
                    dataSourceConnection dc = (dataSourceConnection)bc[0];
                    Console.WriteLine("The current connectionString is listed here: ");
                    Console.WriteLine(dc.connectionString.value);
                    Console.WriteLine(" ");

                    if (strNewConn.Length > 0)
                    {
                        stringProp sp = new stringProp();
                        sp.value = strNewConn;
                        dc.connectionString = sp;
                        c8conn.c8CMS.update(new baseClass[] { dc }, new updateOptions());
                        Console.WriteLine("Success. Your DataSource Connection String was updated.");
                    }

                }
                else
                {
                    Console.WriteLine("No objects found!!" + "<br />" + "<br />");
                }
            }
            catch (Exception ex)
            {
                throw new Exception(ex.Message);
            }
        }

        public void StartOnServer(string[] args, string dispatch, string servicepath)
        {
            try
            {
                if (logon(args, dispatch))
                {
                    string exMessage = "";
                    try
                    {
                        CognosService(servicepath, false);
                    }
                    catch (Exception ex)
                    {
                        Console.WriteLine(ex.Message);
                        exMessage += ex.Message + Environment.NewLine;
                    }
                    try
                    {
                        ArrayList DataList = BuildConnectionList("//dataSource/*");
                        IEnumerable EnumDataList = DataList;
                        if (DataList.Count > 0)
                        {
                            foreach (string[] element in EnumDataList)
                            {

                                changeDBConn(element[1], element[2].Replace("ASPEN\\REPORTING", "SPF-SV-BISTNDBY"));
                                //Console.WriteLine(element[0]);
                                //Console.WriteLine(element[1]);
                                //Console.WriteLine(element[2]);
                                //Console.WriteLine(" ");
                            }
                        }
                    }
                    catch (Exception ex)
                    {
                        exMessage += ex.Message + Environment.NewLine;
                    }
                    if (!exMessage.Equals(""))
                    {
                        throw new Exception(exMessage);
                    }
                }
                else
                {
                    Console.WriteLine("No data sources were found.");
                }
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }

        public void Start(string[] args)
        {
            //StartService("Cognos 8", "MapleDV");
            string exMessage = "";
            try
            {
                StartService("Cognos 8", "MapleDV84");
                StartOnServer(args, "http://mapledv84:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapledv83:9300/p2pd']/agentService[@name='AgentService']");
            }
            catch (Exception ex)
            {
                try
                {
                    StartOnServer(args, "http://mapledv84:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapledv83:9300/p2pd']/agentService[@name='AgentService']");
                }
                catch (Exception exe)
                {
                    exMessage = exe.Message + Environment.NewLine;
                }
                exMessage = ex.Message + Environment.NewLine;
            }
            try
            {
                StartService("Cognos 8", "Maple");
                StartService("Cognos 8", "Maple2");
                StartOnServer(args, "http://maple:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://maple:9300/p2pd']/agentService[@name='AgentService']");
                StartOnServer(args, "http://maple2:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://maple2:9300/p2pd']/agentService[@name='AgentService']");
            }
            catch (Exception ex)
            {
                try
                {
                    StartOnServer(args, "http://maple:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://maple:9300/p2pd']/agentService[@name='AgentService']");
                }
                catch (Exception exe)
                {
                    Console.WriteLine(exe.Message);
                    exMessage += exe.Message + Environment.NewLine;
                }
                exMessage += ex.Message + Environment.NewLine;

                try
                {
                    StartOnServer(args, "http://maple2:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://maple2:9300/p2pd']/agentService[@name='AgentService']");
                }
                catch (Exception exe)
                {
                    Console.WriteLine(exe.Message);
                    exMessage += exe.Message + Environment.NewLine;
                }
                exMessage += ex.Message + Environment.NewLine;
            }
            try
            {
                StartService("Cognos 8", "MapleQA");
                StartOnServer(args, "http://mapleqa:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapleqa:9300/p2pd']/agentService[@name='AgentService']");
            }
            catch (Exception ex)
            {
                try
                {
                    StartOnServer(args, "http://mapleqa:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapleqa:9300/p2pd']/agentService[@name='AgentService']");
                }
                catch (Exception exe)
                {
                    exMessage += exe.Message + Environment.NewLine;
                }
                exMessage += ex.Message + Environment.NewLine;
            }

            //StartOnServer(args, "http://mapledv:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapledv:9300/p2pd']/agentService[@name='AgentService']");

            if (!exMessage.Equals(""))
            {
                throw new Exception(exMessage);
            }
        }

        public void StopOnServer(string[] args, string dispatch, string servicepath)
        {
            try
            {
                if (logon(args, dispatch))
                {
                    string exMessage = "";
                    try
                    {
                        ArrayList DataList = BuildConnectionList("//dataSource/*");
                        IEnumerable EnumDataList = DataList;
                        if (DataList.Count > 0)
                        {
                            foreach (string[] element in EnumDataList)
                            {
                                changeDBConn(element[1], element[2].Replace("SPF-SV-BISTNDBY", "ASPEN\\REPORTING"));
                                //Console.WriteLine(element[0]);
                                //Console.WriteLine(element[1]);
                                //Console.WriteLine(element[2]);
                                //Console.WriteLine(" ");
                            }
                        }
                        else
                        {
                            Console.WriteLine("No data sources were found.");
                        }
                    }
                    catch (Exception ex)
                    {
                        exMessage += ex.Message + Environment.NewLine;
                    }
                    try
                    {
                        CognosService(servicepath, true);
                    }
                    catch (Exception ex)
                    {
                        exMessage += ex.Message + Environment.NewLine;
                    }
                }
            }
            catch (Exception ex)
            {
                throw ex;
            }
        }
        public void Stop(string[] args)
        {
            //StopOnServer(args,"http://mapledv:9300/p2pd/servlet/dispatch","/configuration/dispatcher[@name='http://mapledv:9300/p2pd']/agentService[@name='AgentService']");
            string exMessage = "";
            try
            {
                StopOnServer(args, "http://mapledv84:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapledv83:9300/p2pd']/agentService[@name='AgentService']");
            }
            catch (Exception ex)
            {
                exMessage += ex.Message;
            }
            try
            {
                StopOnServer(args, "http://mapleqa:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://mapleqa:9300/p2pd']/agentService[@name='AgentService']");
            }
            catch (Exception ex)
            {
                exMessage += ex.Message;
            }
            try
            {
                StopOnServer(args, "http://maple2:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://maple2:9300/p2pd']/agentService[@name='AgentService']");
                StopOnServer(args, "http://maple:9300/p2pd/servlet/dispatch", "/configuration/dispatcher[@name='http://maple:9300/p2pd']/agentService[@name='AgentService']");
            }
            catch (Exception ex)
            {
                exMessage += ex.Message;
            }

            if (!exMessage.Equals(""))
            {
                throw new Exception(exMessage);
            }
        }

        static void Main(string[] args)
        {
            try
            {
                if (args.Length <= 0)
                {
                    CreateLogFiles Err = new CreateLogFiles();
                    Err.ErrorLog("log.txt", "To run this program: xETL.exe [Start/Stop (UserID Password)]");
                    Console.WriteLine("To run this program: xETL.exe [Start/Stop (UserID Password)]");
                }
                else if (args[0] == "Start" || args[0] == "start")
                {
                    //CreateLogFiles Err = new CreateLogFiles();
                    Program runner = new Program();
                    args = runner.checkArgs(args);
                    //Err.ErrorLog("log.txt", "user/password" + args[1] + "/" + args[2]);
                    runner.Start(args);
                }
                else if (args[0] == "Stop" || args[0] == "stop")
                {
                    //CreateLogFiles Err = new CreateLogFiles();
                    Program runner = new Program();
                    args = runner.checkArgs(args);
                    //Err.ErrorLog("log.txt", "user/password" + args[1] + "/" + args[2]);
                    runner.Stop(args);
                }
                else
                {
                    CreateLogFiles Err = new CreateLogFiles();
                    Err.ErrorLog("log.txt", "To run this program: xETL.exe [Start/Stop (UserID Password)]");
                    Console.WriteLine("To run this program: xETL.exe [Start/Stop (UserID Password)]");
                }
            }
            catch (Exception ex)
            {
                CreateLogFiles Err = new CreateLogFiles();
                Err.ErrorLog("log.txt", ex.Message);
                Err.ErrorLog("log.txt", ex.StackTrace);
                Console.WriteLine(ex.Message);
            }
        }
    }
}