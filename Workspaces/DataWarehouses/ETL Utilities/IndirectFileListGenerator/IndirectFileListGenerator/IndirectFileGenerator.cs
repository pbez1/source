using System;
using System.Collections.Generic;
using System.Data.Linq;
using System.Data.SqlClient;
using System.IO;
using System.Linq;
using System.Web.Script.Serialization;
using NET_Extensions;

namespace IndirectFileListGenerator
{
    public class IndirectFileListGenerator : IDisposable
    {
        private StreamWriter _log_writer;
        private Configuration _config;

        public IndirectFileListGenerator(string configFilepath)
        {
            if (!File.Exists(configFilepath))
            {
                throw new IndirectFileListGeneratorException("Invalid configuration file path");
            }

            string configText = File.ReadAllText(configFilepath);

            JavaScriptSerializer serializer = new JavaScriptSerializer();

            switch (serializer.Deserialize<Configuration>(configText).AlreadyLoadedFileSourceType)
            {
                case "SQL":
                    _config = serializer.Deserialize<SqlCongfiguration>(configText);
                    break;

                default:
                    throw new IndirectFileListGeneratorException("Unrecognized config file type");
            }

            _config.Validate();

            // create log file directory if needed
            if (!Directory.Exists(_config.LogFileDirectory))
            {
                Directory.CreateDirectory(_config.LogFileDirectory);
            }

            _log_writer = new StreamWriter(_config.LogFilePath);

            try
            { 
                WriteToLog("Configuration:");
                WriteToLog(configText, false);
            }
            catch (Exception e)
            {
                LogException(e);
                throw e;
            }
        }

        public void CreateIndirectFileList()
        {
            try
            {
                
                string[] toExclude = new string[] { _config.IndirectFilepath, _config.DummyFilepath };

                IEnumerable<FileInfo> sourceFiles = GetSourceFiles();

                IEnumerable<string> alreadyloadedFilenames = GetAlreadyLoadedFilenames();

                IEnumerable<string> indirectList =
                     sourceFiles
                    .Where(file => !file.Name.In(alreadyloadedFilenames, true))
                    .Select(file => file.FullName)
                    // exclude indirect file and dummy file from the indirect list if they're in the source directory
                    .Where(filepath => !filepath.In(toExclude, true));
                
                WriteToLog($"Creating indirect file list: {_config.IndirectFilepath}");

                if (indirectList.Count() == 0)
                {
                    WriteToLog($"No files to load.  Adding dummy file: {_config.DummyFilepath}");

                    if (!File.Exists(_config.DummyFilepath))
                    {
                        WriteToLog($"Dummy file does not exist.  Creating file: { _config.DummyFilepath}");
                        File.Create(_config.DummyFilepath);
                    }

                    File.WriteAllText(_config.IndirectFilepath, _config.DummyFilepath);
                }
                else
                {
                    File.WriteAllLines(_config.IndirectFilepath, indirectList);
                }

                WriteToLog($"Created indirect file list:  {_config.IndirectFilepath}");

                WriteToLog("Finished");
            }
            catch (Exception e)
            {
                LogException(e);
                throw e;
            }
        }

        private IEnumerable<FileInfo> GetSourceFiles()
        {
            WriteToLog($"Getting file list from {_config.SourceDirectory}");

            DirectoryInfo dirInfo = new DirectoryInfo(_config.SourceDirectory);
            IEnumerable<FileInfo> files = 
                dirInfo
                .GetFiles()
                .Where(info => 
                    // if EarliestModifiedDate was not suppled (null), then consider all files
                    _config.EarliestModifiedDate == null ||
                    // else only include files last written to on or after the supplied earliest modified date
                    info.LastWriteTime >= _config.EarliestModifiedDate
                );

            WriteToLog($"Found {files.Count()} files in the source directory");

            return files;
        }

        private IEnumerable<string> GetAlreadyLoadedFilenames()
        {
            if (_config.GetType() == typeof(SqlCongfiguration))
            {
                return GetAlreadyLoadedFilenamesFromDatabase();
            }

            throw new IndirectFileListGeneratorException("Unrecognized configuration file type");
        }

        private IEnumerable<string> GetAlreadyLoadedFilenamesFromDatabase()
        {
            SqlCongfiguration sqlConfig = (SqlCongfiguration)_config;

            using (SqlConnection conn = new SqlConnection(sqlConfig.ConnectionString))
            {
                using (DataContext context = new DataContext(conn))
                {
                    return context.ExecuteQuery<string>(sqlConfig.LoadedFilesQuery)
                        // .Name returns the name of the file either as it is in the database or parsed from the filepath in the database
                        .Select(filename => (new FileInfo(filename).Name))
                        // select distinct in case the query didn't specify it
                        .Distinct()
                        .ToArray();
                }
            }
        }

        private void WriteToLog(string logEntry, bool includeTimestamp = true)
        {
            if (logEntry == null)
            {
                return;
            }

            string timestamp =
                includeTimestamp == true ?
                    DateTime.Now.ToString("MM/dd/yyyy H:mm:ss") + ": "
                    : "";

            _log_writer.WriteLine(timestamp + logEntry);
            _log_writer.Flush();
        }

        private void LogException(Exception e)
        {
            WriteToLog($"{e.GetType().Name}: {e.Message}");
            WriteToLog(e.StackTrace, false);
            WriteToLog(e.InnerException?.Message, false);
            WriteToLog(e.InnerException?.StackTrace, false);
        }

        public void Dispose()
        {
            _log_writer?.Dispose();
        }
    }
}
