using System;
using System.Drawing;
using System.IO;
using System.IO.Compression;
using System.Windows.Forms;

namespace Laboratorka14
{
    public partial class Form1 : Form
    {
        TreeView treeView = new TreeView();
        ListView listView = new ListView();
        TextBox infoBox = new TextBox();
        TextBox editorBox = new TextBox();

        Button btnCreateFolder = new Button();
        Button btnDeleteFolder = new Button();
        Button btnCopyFolder = new Button();
        Button btnMoveFolder = new Button();

        Button btnCreateFile = new Button();
        Button btnDeleteFile = new Button();
        Button btnCopyFile = new Button();
        Button btnMoveFile = new Button();

        Button btnReadOnly = new Button();
        Button btnHidden = new Button();
        Button btnSaveText = new Button();
        Button btnZip = new Button();
        Button btnUnzip = new Button();

        string selectedFolder = "";
        string selectedFile = "";

        public Form1()
        {
            CreateInterface();
            LoadDrives();
        }

        private void CreateInterface()
        {
            Text = "Laboratorka 14";
            Width = 1450;
            Height = 780;
            StartPosition = FormStartPosition.CenterScreen;
            Font = new Font("Segoe UI", 10);

            treeView.Location = new Point(10, 10);
            treeView.Size = new Size(330, 690);
            treeView.BeforeExpand += TreeView_BeforeExpand;
            treeView.AfterSelect += TreeView_AfterSelect;

            listView.Location = new Point(360, 10);
            listView.Size = new Size(470, 280);
            listView.View = View.Details;
            listView.FullRowSelect = true;
            listView.GridLines = true;
            listView.Columns.Add("Name", 240);
            listView.Columns.Add("Type", 100);
            listView.Columns.Add("Size", 100);
            listView.SelectedIndexChanged += ListView_SelectedIndexChanged;

            infoBox.Location = new Point(360, 310);
            infoBox.Size = new Size(470, 120);
            infoBox.Multiline = true;
            infoBox.ReadOnly = true;
            infoBox.ScrollBars = ScrollBars.Vertical;

            editorBox.Location = new Point(850, 10);
            editorBox.Size = new Size(550, 550);
            editorBox.Multiline = true;
            editorBox.ScrollBars = ScrollBars.Vertical;

            SetButton(btnCreateFolder, "Create Folder", 360, 450, BtnCreateFolder_Click);
            SetButton(btnDeleteFolder, "Delete Folder", 520, 450, BtnDeleteFolder_Click);
            SetButton(btnCopyFolder, "Copy Folder", 680, 450, BtnCopyFolder_Click);
            SetButton(btnMoveFolder, "Move Folder", 360, 510, BtnMoveFolder_Click);

            SetButton(btnCreateFile, "Create File", 520, 510, BtnCreateFile_Click);
            SetButton(btnDeleteFile, "Delete File", 680, 510, BtnDeleteFile_Click);
            SetButton(btnCopyFile, "Copy File", 360, 570, BtnCopyFile_Click);
            SetButton(btnMoveFile, "Move File", 520, 570, BtnMoveFile_Click);

            SetButton(btnReadOnly, "ReadOnly", 680, 570, BtnReadOnly_Click);
            SetButton(btnHidden, "Hidden", 360, 630, BtnHidden_Click);
            SetButton(btnZip, "ZIP", 520, 630, BtnZip_Click);
            SetButton(btnUnzip, "UNZIP", 680, 630, BtnUnzip_Click);

            SetButton(btnSaveText, "Save Text", 850, 580, BtnSaveText_Click);

            Controls.Add(treeView);
            Controls.Add(listView);
            Controls.Add(infoBox);
            Controls.Add(editorBox);

            Controls.Add(btnCreateFolder);
            Controls.Add(btnDeleteFolder);
            Controls.Add(btnCopyFolder);
            Controls.Add(btnMoveFolder);

            Controls.Add(btnCreateFile);
            Controls.Add(btnDeleteFile);
            Controls.Add(btnCopyFile);
            Controls.Add(btnMoveFile);

            Controls.Add(btnReadOnly);
            Controls.Add(btnHidden);
            Controls.Add(btnZip);
            Controls.Add(btnUnzip);
            Controls.Add(btnSaveText);
        }

        private void SetButton(Button button, string text, int x, int y, EventHandler click)
        {
            button.Text = text;
            button.Location = new Point(x, y);
            button.Size = new Size(145, 45);
            button.Font = new Font("Segoe UI", 10);
            button.Click += click;
        }

        private void LoadDrives()
        {
            treeView.Nodes.Clear();

            foreach (DriveInfo drive in DriveInfo.GetDrives())
            {
                TreeNode node = new TreeNode(drive.Name);
                node.Tag = drive.Name;
                node.Nodes.Add("...");
                treeView.Nodes.Add(node);
            }
        }

        private void TreeView_BeforeExpand(object sender, TreeViewCancelEventArgs e)
        {
            if (e.Node.Nodes.Count != 1 || e.Node.Nodes[0].Text != "...")
                return;

            e.Node.Nodes.Clear();

            try
            {
                foreach (string directory in Directory.GetDirectories(e.Node.Tag.ToString()))
                {
                    DirectoryInfo info = new DirectoryInfo(directory);

                    TreeNode node = new TreeNode(info.Name);
                    node.Tag = info.FullName;
                    node.Nodes.Add("...");
                    e.Node.Nodes.Add(node);
                }
            }
            catch
            {
            }
        }

        private void TreeView_AfterSelect(object sender, TreeViewEventArgs e)
        {
            selectedFolder = e.Node.Tag.ToString();
            selectedFile = "";

            LoadFiles(selectedFolder);
            ShowFolderInfo(selectedFolder);
        }

        private void LoadFiles(string path)
        {
            listView.Items.Clear();

            try
            {
                foreach (string file in Directory.GetFiles(path))
                {
                    FileInfo info = new FileInfo(file);

                    ListViewItem item = new ListViewItem(info.Name);
                    item.SubItems.Add(info.Extension);
                    item.SubItems.Add((info.Length / 1024) + " KB");
                    item.Tag = info.FullName;

                    listView.Items.Add(item);
                }
            }
            catch
            {
            }
        }

        private void ShowFolderInfo(string path)
        {
            try
            {
                DirectoryInfo folder = new DirectoryInfo(path);

                infoBox.Text =
                    "Folder: " + folder.Name + Environment.NewLine +
                    "Path: " + folder.FullName + Environment.NewLine +
                    "Created: " + folder.CreationTime + Environment.NewLine +
                    "Last Write: " + folder.LastWriteTime + Environment.NewLine +
                    "Attributes: " + folder.Attributes;
            }
            catch
            {
            }
        }

        private void ListView_SelectedIndexChanged(object sender, EventArgs e)
        {
            if (listView.SelectedItems.Count == 0)
                return;

            selectedFile = listView.SelectedItems[0].Tag.ToString();
            ShowFileInfo(selectedFile);
            LoadTextFile(selectedFile);
        }

        private void ShowFileInfo(string path)
        {
            try
            {
                FileInfo file = new FileInfo(path);

                infoBox.Text =
                    "File: " + file.Name + Environment.NewLine +
                    "Path: " + file.FullName + Environment.NewLine +
                    "Size: " + file.Length + " bytes" + Environment.NewLine +
                    "Created: " + file.CreationTime + Environment.NewLine +
                    "Attributes: " + file.Attributes;
            }
            catch
            {
            }
        }

        private void LoadTextFile(string path)
        {
            editorBox.Clear();

            try
            {
                string ext = Path.GetExtension(path).ToLower();

                if (ext == ".txt" || ext == ".cs" || ext == ".json" || ext == ".xml" || ext == ".html" || ext == ".css")
                    editorBox.Text = File.ReadAllText(path);
            }
            catch
            {
            }
        }

        private void RefreshCurrentFolder()
        {
            if (selectedFolder != "")
                LoadFiles(selectedFolder);
        }

        private void BtnCreateFolder_Click(object sender, EventArgs e)
        {
            if (selectedFolder == "")
                return;

            string path = Path.Combine(selectedFolder, "NewFolder");

            try
            {
                Directory.CreateDirectory(path);
                MessageBox.Show("Folder created");
                LoadDrives();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnDeleteFolder_Click(object sender, EventArgs e)
        {
            if (selectedFolder == "")
                return;

            try
            {
                Directory.Delete(selectedFolder, true);
                MessageBox.Show("Folder deleted");
                LoadDrives();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnCopyFolder_Click(object sender, EventArgs e)
        {
            if (selectedFolder == "")
                return;

            string newFolder = selectedFolder + "_copy";

            try
            {
                CopyDirectory(selectedFolder, newFolder);
                MessageBox.Show("Folder copied");
                LoadDrives();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnMoveFolder_Click(object sender, EventArgs e)
        {
            if (selectedFolder == "")
                return;

            string newFolder = selectedFolder + "_moved";

            try
            {
                Directory.Move(selectedFolder, newFolder);
                MessageBox.Show("Folder moved");
                LoadDrives();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnCreateFile_Click(object sender, EventArgs e)
        {
            if (selectedFolder == "")
                return;

            string path = Path.Combine(selectedFolder, "newfile.txt");

            try
            {
                File.WriteAllText(path, "Laboratorka 14");
                MessageBox.Show("File created");
                RefreshCurrentFolder();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnDeleteFile_Click(object sender, EventArgs e)
        {
            if (selectedFile == "")
                return;

            try
            {
                File.Delete(selectedFile);
                selectedFile = "";
                editorBox.Clear();
                MessageBox.Show("File deleted");
                RefreshCurrentFolder();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnCopyFile_Click(object sender, EventArgs e)
        {
            if (selectedFile == "")
                return;

            string folder = Path.GetDirectoryName(selectedFile);
            string name = Path.GetFileNameWithoutExtension(selectedFile);
            string ext = Path.GetExtension(selectedFile);
            string newFile = Path.Combine(folder, name + "_copy" + ext);

            try
            {
                File.Copy(selectedFile, newFile, true);
                MessageBox.Show("File copied");
                RefreshCurrentFolder();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnMoveFile_Click(object sender, EventArgs e)
        {
            if (selectedFile == "")
                return;

            string folder = Path.GetDirectoryName(selectedFile);
            string name = Path.GetFileNameWithoutExtension(selectedFile);
            string ext = Path.GetExtension(selectedFile);
            string newFile = Path.Combine(folder, name + "_moved" + ext);

            try
            {
                File.Move(selectedFile, newFile);
                selectedFile = newFile;
                MessageBox.Show("File moved");
                RefreshCurrentFolder();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnReadOnly_Click(object sender, EventArgs e)
        {
            ChangeAttribute(FileAttributes.ReadOnly);
        }

        private void BtnHidden_Click(object sender, EventArgs e)
        {
            ChangeAttribute(FileAttributes.Hidden);
        }

        private void ChangeAttribute(FileAttributes attribute)
        {
            try
            {
                if (selectedFile != "")
                {
                    FileAttributes attributes = File.GetAttributes(selectedFile);

                    if ((attributes & attribute) == attribute)
                        attributes &= ~attribute;
                    else
                        attributes |= attribute;

                    File.SetAttributes(selectedFile, attributes);
                    ShowFileInfo(selectedFile);
                }
                else if (selectedFolder != "")
                {
                    FileAttributes attributes = File.GetAttributes(selectedFolder);

                    if ((attributes & attribute) == attribute)
                        attributes &= ~attribute;
                    else
                        attributes |= attribute;

                    File.SetAttributes(selectedFolder, attributes);
                    ShowFolderInfo(selectedFolder);
                }

                MessageBox.Show("Attribute changed");
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnSaveText_Click(object sender, EventArgs e)
        {
            if (selectedFile == "")
                return;

            try
            {
                File.WriteAllText(selectedFile, editorBox.Text);
                MessageBox.Show("Text saved");
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnZip_Click(object sender, EventArgs e)
        {
            if (selectedFolder == "")
                return;

            string zipPath = selectedFolder + ".zip";

            try
            {
                if (File.Exists(zipPath))
                    File.Delete(zipPath);

                ZipFile.CreateFromDirectory(selectedFolder, zipPath);
                MessageBox.Show("ZIP created");
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void BtnUnzip_Click(object sender, EventArgs e)
        {
            OpenFileDialog dialog = new OpenFileDialog();
            dialog.Filter = "ZIP files|*.zip";

            if (dialog.ShowDialog() != DialogResult.OK)
                return;

            string folder = Path.Combine(Path.GetDirectoryName(dialog.FileName), Path.GetFileNameWithoutExtension(dialog.FileName) + "_unzip");

            try
            {
                ZipFile.ExtractToDirectory(dialog.FileName, folder);
                MessageBox.Show("ZIP extracted");
                LoadDrives();
            }
            catch (Exception ex)
            {
                MessageBox.Show(ex.Message);
            }
        }

        private void CopyDirectory(string source, string destination)
        {
            Directory.CreateDirectory(destination);

            foreach (string file in Directory.GetFiles(source))
            {
                string newFile = Path.Combine(destination, Path.GetFileName(file));
                File.Copy(file, newFile, true);
            }

            foreach (string directory in Directory.GetDirectories(source))
            {
                string newDirectory = Path.Combine(destination, Path.GetFileName(directory));
                CopyDirectory(directory, newDirectory);
            }
        }
    }
}
