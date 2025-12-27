using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Linq;
using System.Text.RegularExpressions;
using System.Web.Script.Serialization;
using System.IO;
using System.Timers;
using System.Data.Linq;
using NET_Extensions;

namespace FileMover
{
    public class FileMover
    {
        private StreamWriter _log_writer;
        private Configuration _config;

        public FileMover(string configFilepath)
        {
            try
            {
                if (!File.Exists(configFilepath))
                {
                    throw new FileMoverException("Invalid configuration file path");
                }

                string configText = File.ReadAllText(configFilepath);

                JavaScriptSerializer serializer = new JavaScriptSerializer();

                switch (serializer.Deserialize<Configuration>(configText).AlreadyLoadedFileSourceType)
                {
                    case "SQL":

                        _config = serializer.Deserialize<SqlCongfiguration>(configText);
                        _config.Validate();
                        break;

                    default:

                        throw new FileMoverException("Unrecognized config file type");
                }

                // create log file directory if needed
                if (!Directory.Exists(_config.LogFileDirectory))
                {
                    Directory.CreateDirectory(_config.LogFileDirectory);
                }

                _log_writer = new StreamWriter(_config.LogFilePath);

                WriteToLog("Configuration:");
                WriteToLog(configText, false);

                MoveFilesToTarget();
            }
            catch (Exception e)
            {
                LogException(e);
                throw e;
            }
            finally
            {
                _log_writer?.Dispose();
            }
        }

        private void MoveFilesToTarget()
        {
            Timer timer = null;

            try
            {
                if (_config.TimeoutSeconds > 0)
                {
                    timer = new Timer(_config.TimeoutSeconds * 1000);
                    timer.Elapsed += (sender, e) =>
                    {
                        WriteToLog("Timed out while copying files");
                        throw new FileMoverException("Timed out while copying files");
                    };
                    timer.Start();
                }

                IEnumerable<FileInfo> sourceFiles = GetSourceFiles();

                IEnumerable<string> alreadyloadedFilenames = GetAlreadyLoadedFilenames();

                IEnumerable<FileInfo> filesToLoad = sourceFiles
                        .Where(file => !file.Name.In(alreadyloadedFilenames, true))
                        .Where(file => _config.FilenameMatchesIncludedRegex(file.Name))
                        .Where(file => !_config.FilenameMatchesExcludedRegex(file.Name));

                if (_config.ErrorOnUnmatchedFilename)
                {
                    IEnumerable<FileInfo> unmatchedFiles = sourceFiles
                         .Where(file => !_config.FilenameMatchesIncludedRegex(file.Name))
                         .Where(file => !_config.FilenameMatchesExcludedRegex(file.Name));

                    if (unmatchedFiles.Any())
                    {
                        WriteToLog("Unmatched files found");

                        foreach (FileInfo file in unmatchedFiles)
                        {
                            WriteToLog(file.FullName, false);
                        }

                        throw new FileMoverException("Unmatched source files found in the source directory");
                    }
                }

                if (_config.ClearTargetDirectory)
                {
                    string targetDirectory = _config.TargetDirectory;

                    WriteToLog($"Clearing target directory: {targetDirectory}");

                    DirectoryInfo targetInfo = new DirectoryInfo(targetDirectory);
                    foreach (FileInfo file in targetInfo.GetFiles())
                    {
                        WriteToLog($"Deleting {file.FullName}");

                        file.Delete();

                        WriteToLog($"Deleted {file.FullName}");
                    }
                }

                foreach (FileInfo file in filesToLoad)
                {
                    string targetPath = Path.Combine(_config.TargetDirectory, file.Name);

                    WriteToLog($"Copying {file.FullName} to {targetPath}");

                    FileInfo copy = file.CopyTo(targetPath);

                    WriteToLog($"Copied {file.FullName} to {copy.FullName}");
                }

                WriteToLog("Copying finished");

                WriteToLog($"Creating indirect file list:  {_config.IndirectFilepath}");

                IEnumerable<string> targetFilepaths = filesToLoad.Select(file => Path.Combine(_config.TargetDirectory, file.Name));
                File.WriteAllLines(_config.IndirectFilepath, targetFilepaths);

                WriteToLog($"Created indirect file list:  {_config.IndirectFilepath}");

                WriteToLog("Finished");
            }
            catch (Exception e)
            {
                LogException(e);
                throw e;
            }
            finally
            {
                timer?.Stop();
                timer?.Dispose();
            }
        }

        private IEnumerable<FileInfo> GetSourceFiles()
        {
            WriteToLog($"Getting file list from {_config.SourceDirectory}");

            DirectoryInfo dirInfo = new DirectoryInfo(_config.SourceDirectory);
            IEnumerable<FileInfo> files =  dirInfo.GetFiles();

            WriteToLog($"Found {files.Count()} files in the source directory");

            return files;
        }

        private IEnumerable<string> GetAlreadyLoadedFilenames()
        {
            if (_config.GetType() == typeof(SqlCongfiguration))
            {
                return GetAlreadyLoadedFilenamesFromDatabase();
            }

            throw new FileMoverException("Unrecognized configuration file type");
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
    }
}
