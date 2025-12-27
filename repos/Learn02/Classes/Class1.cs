using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using Learn02.Classes;

namespace Learn02.Classes {
    public class TwitterFace {
        public void Like() {
            string name = "";
            List<string> names = new List<string>();

            do {
                Console.Write("Enter a name (enter to quit): ");
                name = Console.ReadLine();

                if (!string.IsNullOrEmpty(name)) {
                    names.Add(name);
                    }

                } while (!String.IsNullOrEmpty(name));

            switch (names.Count) {
                case 0:
                    break;
                case 1:
                    Console.WriteLine("{0} likes your post.", names[0]);
                    break;
                case 2:
                    Console.WriteLine("{0} and {1} like your post, ", names[0], names[1]);
                    break;
                default:
                    Console.WriteLine("{0} and {1} like your post and {2} other people.", names[0], names[1], names.Count - 2);
                    break;
                }
            }

        public void ReverseName() {
            string name;

            Console.Write("Please enter your name: ");
            name = Console.ReadLine();

            char[] chars = name.ToCharArray();
            Array.Reverse(chars);
            string revName = new string(chars);

            Console.WriteLine("Reversed name {0}: ", revName);
            }

        public void UniqueNum(int MaxArraySize) {
            bool found = false;
            int num = 0;
            string snum = "";

            int[] nums = new int[MaxArraySize];
            int[] sortedArray = new int[MaxArraySize];

            for (int i = 0; i < MaxArraySize; i++) {
                Console.Write("Please enter number {0}: ", (i + 1).ToString());
                snum = Console.ReadLine();

                if (!string.IsNullOrEmpty(snum)) {
                    num = Convert.ToInt32(snum);

                    // Make sure it's not already in the array.
                    found = false;
                    for (int j = 0; j <= i; j++) {
                        if (nums[j] == num) {
                            Console.WriteLine("{0} already exists in the array.  Try again", num);
                            i--;
                            found = true;
                            break;
                            }
                        }

                    if (!found) {
                        nums[i] = num;
                        }
                    }
                }

            foreach (int eachNum in nums) {
                Console.WriteLine(eachNum);
                }

            Array.Sort(nums);

            foreach (int eachNum in nums) {
                Console.WriteLine(eachNum);
                }
            }

        public void Consecutive(int MaxSeries) {
            string sInput;

            Console.Write("Enter a series of numbers separated by dash \"-\": ");
            sInput = Console.ReadLine();

            string[] sElements = sInput.Split('-');

            int[] nums = new int[sElements.Length];
            int i = 0;
            while (i < sElements.Length) {
                if (!string.IsNullOrWhiteSpace(sElements[i])) {
                    nums[i] = Convert.ToInt32(sElements[i]);
                    }
                i++;
                }

            //Array.Sort(nums);

            if (nums[0] > nums[1]) {
                // Descending
                i = 1;
                while (i < nums.Length) {
                    if (!(nums[i] == nums[i-1] - 1)) {
                        Console.WriteLine("Series is not consecutive.  {0} is not one less than {1}", nums[i], nums[i-1]);
                        break;
                        }
                    i++;
                    }

                if (i == nums.Length) {
                    Console.WriteLine("Series is consecutive in a descending manner.");
                    }
                }
            else {
                //Ascending
                i = 0;
                while (i < nums.Length - 1) {
                    if (!(nums[i] == nums[i + 1] - 1)) {
                        Console.WriteLine("Series is not consecutive.  {0} is not one greater than {1}", nums[i + 1], nums[i]);
                        break;
                        }
                    i++;
                    }

                if (i == nums.Length - 1) {
                    Console.WriteLine("Series is consecutive in an ascending manner.");
                    }
                }
            }
        }
    }
