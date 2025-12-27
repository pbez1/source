using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace IndirectFileListGenerator
{
    public class IndirectFileListGeneratorException : Exception
    {
        public IndirectFileListGeneratorException(string message) : base(message) 
        {
        }
    }
}
