using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Reflection;
using System.Text;
using System.Threading.Tasks;

namespace IndirectFileListGenerator
{
    class Program
    {
        static void Main(string[] args)
        {
            List<string> log = new List<string>();

            try
            {
                log.Add(String.Join(" ", args));

                if (args.Length != 1)
                {
                    throw new Exception("The configuration filepath should be the only parameter");
                }

                using (IndirectFileListGenerator generator = new IndirectFileListGenerator(args[0]))
                {
                    generator.CreateIndirectFileList();
                }

                log.Add("Successful execution");
            }
            catch (Exception e)
            {
                log.Add(e.Message);
                log.Add(e.StackTrace);

                if (e.InnerException != null)
                {
                    log.Add(e.InnerException.Message);
                    log.Add(e.InnerException.StackTrace);
                }

                Environment.ExitCode = 1;
            }
            finally
            {
                string appDirectory = Path.GetDirectoryName(
                        Assembly.GetExecutingAssembly().Location
                    );

                string logFilepath = Path.Combine(appDirectory, $"log_{DateTime.Now.ToString("yyyyMMdd_Hmmss")}.txt");
                File.WriteAllLines(logFilepath, log.ToArray());
            }
        }
    }
}
