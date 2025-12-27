using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace Learn01.Math {
    public class Calculator {
        public int Add(int a, int b) {
            if (a < 10) {
                a = 10;
                }

            return a + b;
            }
        }

    public class MinMax {
        public int CompareTwoNums(int a, int b) {
            return (a > b) ? a : b;
            }
        }

    public class PhotoAspect {
        public string Portrait(int a, int b) {
            return (a > b) ? "Landscape" : "Portrait";
            }
        }

    public class SpeedCheck {
        public void Suspended(int limit, int speed) {
            int diff = speed - limit;
            int demerits = diff / 5;

            if (diff <= 0) {
                Console.WriteLine("Ok");
                }
            else if (demerits <= 12) {
                Console.WriteLine(string.Format("You have {0} demerits!", demerits));
                }
            else {
                Console.WriteLine("Your license is suspended!!!");
                }
            }
        }

    public class Multiple {
        public int Factor(int number, int divisor) {
            int count = 0;
            for (int i = 0; i <= 100; i++) {
                if (i % 3 == 0) {
                    count++;
                    }
                }

            return count;
            }

        public int Factorial(int number) {
            if (number == 1) {
                return 1;
                }
            else {
                return number * Factorial(number - 1);
                }
            }
        }

    public class Esp {
        public void Guess(int MaxValue, int MaxGuess) {
            int target;
            int guessedNum;
            int i = 0;

            Random rand = new Random();
            target = rand.Next(1, MaxValue);

            Console.WriteLine("Target is: {0}", target);
            Console.WriteLine("");

            Console.WriteLine("Guess a number between 1 and {0}.  You get {1} guesses", MaxValue, MaxGuess);
            while (i < MaxGuess) {
                Console.Write("Take a guess ({0}): ", i + 1);
                guessedNum = Convert.ToInt32(Console.ReadLine());

                if (guessedNum == target) {
                    Console.WriteLine("You Won!");
                    break;
                    }
                else {
                    if (i < MaxGuess - 1) {
                        Console.WriteLine("Nice try, but that's incorrect.  Try again.");
                        }
                    else {
                        Console.WriteLine("You Lost!");
                        }
                    }

                i++;
                }
            }
        }

    public class GetMaxNum {
        public int GetArrayMax() {
            int iMax;
            int maxNum = 0;

            Console.Write("Enter a series of numbers separated by commas.");
            string series = Console.ReadLine();

            string[] sary = series.Split(',');

            foreach(string s in sary) {
                iMax = Convert.ToInt32(s);

                if (iMax > maxNum) {
                    maxNum = iMax;
                    }
                }

            return maxNum;
            }
        }
    }
