using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Learn01.Math;

namespace Learn01 {
     class Program {
        static void Main(string[] args) {
            int num1 = 0;
            int num2 = 0;
            int rslt = 0;
            string srslt = "";
            string snum = "";

            GetMaxNum maxNum = new GetMaxNum();

            Console.WriteLine("Maximum number is: {0}", maxNum.GetArrayMax());
            }
        }
    }