using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Data;
using System.Drawing;
using System.Linq;
using System.Text;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace OSUpgrade
{
    public partial class Form1 : Form
    {
        public Form1()
        {
            InitializeComponent();
        }

        private void sysinfoBindingNavigatorSaveItem_Click(object sender, EventArgs e)
        {
            this.Validate();
            this.sysinfoBindingSource.EndEdit();
            this.tableAdapterManager.UpdateAll(this.ds_sysinfo);

        }

        private void Form1_Load(object sender, EventArgs e)
        {
            // TODO: This line of code loads data into the 'ds_sysinfo.sysinfo' table. You can move, or remove it, as needed.
            this.sysinfoTableAdapter.Fill(this.ds_sysinfo.sysinfo);

        }

        private void btnClose_Click(object sender, EventArgs e)
        {
            this.Close();
        }

        private void sysinfoBindingSource_CurrentChanged(object sender, EventArgs e)
        {

        }

        private void sysinfoDataGridView_CellContentClick(object sender, DataGridViewCellEventArgs e)
        {

        }
    }
}
