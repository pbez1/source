using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace FileMover
{
    public class FileMoverException : Exception
    {
        public FileMoverException(string message) : base(message)
        {
        }
    }

    public class FileMoverConfigurationException : Exception
    {
        public FileMoverConfigurationException(string message) : base(message)
        {
        }
    }
}
