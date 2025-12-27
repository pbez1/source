using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;

namespace RowDelimiterNormalizer
{
    class RowDelimiterNormalizer
    {
        /// <summary>
        /// </summary>
        /// <param name="args">
        /// parameters:  -filepath, -encoding (ASCII, UTF8), -filetype (indirect, direct), -logdirectory
        /// </param>
        static void Main(string[] args)
        {
            StreamWriter logger = null;

            try
            { 
                if (args.Length != 8)
                {
                    throw new Exception("Invalid input");
                }

                Dictionary<string, string> argDictionary = new Dictionary<string, string>();

                for (int i = 0; i < args.Length; i = i + 2)
                {
                    argDictionary.Add(
                        key: args[i].Trim().ToLower(),
                        value: args[i + 1].Trim().ToLower()
                    );
                }

                string logFilename = "RowDelimiterNormalizer_" + DateTime.Now.ToString("yyyyMMdd_HHmmss") + ".log";

                string logFilepath = Path.Combine(argDictionary["-logdirectory"], logFilename);

                logger = new StreamWriter(logFilepath);

                WriteLog(logger, "Arguments:");

                foreach (KeyValuePair<string, string> keyValue in argDictionary)
                {
                    WriteLog(logger, $"{keyValue.Key}:  {keyValue.Value}");
                }

                Encoding encoding;

                switch (argDictionary["-encoding"])
                {
                    case "ascii":
                        encoding = Encoding.ASCII;
                        break;
                    case "utf8":
                        encoding = Encoding.UTF8;
                        break;
                    default:
                        throw new Exception("Unrecognized encoding");
                }

                string filepath = argDictionary["-filepath"];

                switch (argDictionary["-filetype"])
                {
                    case "direct":
                        NormalizeNewLines(filepath, encoding, logger);
                        break;
                    case "indirect":
                        NormalizeNewLinesIndirectFile(filepath, encoding, logger);
                        break;
                    default:
                        throw new Exception("Invalid file type value");
                }
            }
            catch (Exception e)
            {
                string error =
                    e.Message + Environment.NewLine +
                    e.StackTrace + Environment.NewLine +
                    e.InnerException?.Message +
                    e.InnerException?.StackTrace;

                // if no logger is available yet
                if (logger == null)
                {

                    string appDirectory = Path.GetDirectoryName(
                        Assembly.GetExecutingAssembly().Location
                    );

                    string path = Path.Combine(appDirectory, $"log_{DateTime.Now.ToString("yyyyMMdd_Hmmss")}.txt");
                    File.WriteAllText(path, error);
                }
                else
                {
                    WriteLog(logger, error);
                }
                
                Environment.ExitCode = 1;
            }
            finally
            {
                logger?.Close();
                logger?.Dispose();
            }
        }

        private static void NormalizeNewLinesIndirectFile(string filepath, Encoding encoding, StreamWriter logger)
        {
            string[] filepaths = File.ReadAllLines(filepath);

            if (filepaths.Any(path => !File.Exists(path)))
            {
                throw new Exception("Invalid indirect file filepath");
            }

            foreach (string path in filepaths)
            {
                NormalizeNewLines(path, encoding, logger);
            }
        }

        private static void NormalizeNewLines(string filepath, Encoding encoding, StreamWriter logger)
        {
            WriteLog(logger, $"Normalizing {filepath}");

            if (!File.Exists(filepath))
            {
                throw new Exception("Invalid filepath");
            }

            string[] contents = File.ReadAllLines(filepath);
            File.WriteAllLines(filepath, contents, encoding);
            WriteLog(logger, $"Normalized {filepath}");
        }

        private static void WriteLog(StreamWriter logger, string message)
        {
            logger.WriteLine(
                DateTime.Now.ToString("MM/dd/yyyy H:mm:ss") + " - " + message
            );

            logger.Flush();
        }
    }
}
