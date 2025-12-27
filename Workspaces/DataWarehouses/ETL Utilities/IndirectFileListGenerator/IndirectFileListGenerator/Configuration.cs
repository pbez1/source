using NET_Extensions;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace IndirectFileListGenerator
{
    public class Configuration
    {
        private string[] _valid_already_loaded_file_source_types = { "SQL" };


        private string _already_loaded_file_source_type;
        public string AlreadyLoadedFileSourceType
        {
            get { return _already_loaded_file_source_type; }
            set
            {
                _already_loaded_file_source_type = value.ToUpper().Trim();
            }
        }

        public string SourceDirectory;

        public string LogFileDirectory;

        public string LogFileBaseName;

        /// <summary>
        /// Use this to put into the indirect file list if no files to load are found.  This will prevent the session from crashing.
        /// This should be the path of an empty file or if no file exists at that path, one will be created.
        /// </summary>
        public string DummyFilepath;

        public string LogFilePath
        {
            get
            {
                return Path.Combine(
                    path1: LogFileDirectory,
                    path2: LogFileBaseName + DateTime.Now.ToString("_yyyyMMdd_Hmmss") + ".txt"
                );
            }
        }

        public bool ClearTargetDirectory;

        public bool ErrorOnUnmatchedFilename;

        public string IndirectFilepath;

        /// <summary>
        /// Only consider including files from the source folder with a modified date no earlier than this.
        /// </summary>
        public DateTime? EarliestModifiedDate;

        public virtual void Validate()
        {
            if (!AlreadyLoadedFileSourceType.In(_valid_already_loaded_file_source_types, true))
            {
                throw new IndirectFileListGeneratorException($"Invalid configuration value for {nameof(AlreadyLoadedFileSourceType)}");
            }
            if (!Directory.Exists(SourceDirectory))
            {
                throw new IndirectFileListGeneratorException($"Invalid configuration value for  {nameof(SourceDirectory)}");
            }
        }
    }

    public class SqlCongfiguration : Configuration
    {
        public string ConnectionString;

        public string LoadedFilesQuery;

        public override void Validate()
        {
            base.Validate();

            if (String.IsNullOrWhiteSpace(ConnectionString))
            {
                throw new IndirectFileListGeneratorException($"When using a SQL configuration you muust provide a value for { nameof(ConnectionString)}");
            }

            if (String.IsNullOrWhiteSpace(LoadedFilesQuery))
            {
                throw new IndirectFileListGeneratorException($"When using a SQL configuration must provide a value for { nameof(LoadedFilesQuery)}");
            }
        }
    }
}
