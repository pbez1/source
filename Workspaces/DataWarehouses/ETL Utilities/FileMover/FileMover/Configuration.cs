using NET_Extensions;
using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Text;
using System.Text.RegularExpressions;
using System.Threading.Tasks;

namespace FileMover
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

        public string TargetDirectory;

        public int TimeoutSeconds;

        private string[] _included_filename_patterns;
        public string[] IncludedFilenamePatterns
        {
            get { return _included_filename_patterns; }
            set
            {
                _included_filename_patterns = value;
                _included_filename_regexes = value.Select(pattern => new Regex(pattern, RegexOptions.IgnoreCase));
            }
        }

        private IEnumerable<Regex> _included_filename_regexes;
        public IEnumerable<Regex> IncludedFilenameRegexes => _included_filename_regexes;

        private string[] _excluded_filename_patterns;
        public string[] ExcludedFilenamePatterns
        {
            get { return _excluded_filename_patterns; }
            set
            {
                _excluded_filename_patterns = value;
                _excluded_filename_regexes = value.Select(pattern => new Regex(pattern, RegexOptions.IgnoreCase));
            }
        }

        private IEnumerable<Regex> _excluded_filename_regexes;
        public IEnumerable<Regex> ExcludedFilenameRegexes => _excluded_filename_regexes;

        public string LogFileDirectory;

        public string LogFilePath
        {
            get
            {
                return Path.Combine(
                    path1: LogFileDirectory,
                    path2: System.Diagnostics.Process.GetCurrentProcess().ProcessName + "_" + DateTime.Now.ToString("_yyyyMMdd_Hmmss") + ".txt"
                );
            }
        }

        public bool ClearTargetDirectory;

        public bool ErrorOnUnmatchedFilename;

        public string IndirectFilepath;

        public virtual void Validate()
        {
            if (!AlreadyLoadedFileSourceType.In(_valid_already_loaded_file_source_types, true))
            {
                throw new FileMoverConfigurationException($"Invalid {nameof(AlreadyLoadedFileSourceType)}");
            }
            if (!Directory.Exists(SourceDirectory))
            {
                throw new FileMoverConfigurationException($"Invalid {nameof(SourceDirectory)}");
            }

            if (!Directory.Exists(TargetDirectory))
            {
                throw new FileMoverConfigurationException($"Invalid {nameof(TargetDirectory)}");
            }

            if (String.Compare(SourceDirectory, TargetDirectory, true) == 0)
            {
                throw new FileMoverConfigurationException($"{nameof(SourceDirectory)} must be different than {nameof(TargetDirectory)} ");
            }

            if (TimeoutSeconds < 0)
            {
                throw new FileMoverConfigurationException($"{nameof(TimeoutSeconds)} must be at least 0");
            }

            if (IncludedFilenamePatterns == null || !IncludedFilenamePatterns.Any())
            {
                throw new FileMoverConfigurationException("Must include at least one filename pattern");
            }
        }

        public bool FilenameMatchesIncludedRegex(string filename)
        {
            return IncludedFilenameRegexes == null ||
                IncludedFilenameRegexes.Any(regex => regex.IsMatch(filename));
        }

        public bool FilenameMatchesExcludedRegex(string filename)
        {
            return ExcludedFilenameRegexes != null &&
                ExcludedFilenameRegexes.Any(regex => regex.IsMatch(filename));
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
                throw new FileMoverConfigurationException($"Must provide a value for { nameof(ConnectionString)}");
            }

            if (String.IsNullOrWhiteSpace(LoadedFilesQuery))
            {
                throw new FileMoverConfigurationException($"Must provide a value for { nameof(LoadedFilesQuery)}");
            }
        }
    }
}
