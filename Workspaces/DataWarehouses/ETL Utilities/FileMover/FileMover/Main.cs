using System;
using System.Collections.Generic;
using System.IO;

namespace FileMover
{
    public class FileMoverUI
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

                FileMover mover = new FileMover(args[0]);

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
            }
            finally
            {
                string logFilepath = Path.Combine(System.Environment.CurrentDirectory, $"log_{DateTime.Now.ToString("yyyyMMdd_Hmmss")}.txt");
                File.WriteAllLines(logFilepath, log.ToArray());
            }
        }
    }
}
