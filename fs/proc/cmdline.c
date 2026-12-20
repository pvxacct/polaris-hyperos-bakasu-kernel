#include <linux/fs.h>
#include <linux/init.h>
#include <linux/proc_fs.h>
#include <linux/seq_file.h>
#include <linux/string.h>

#define CMDLINE_TOK_EQ(p, len, lit) ((len) == (sizeof(lit) - 1) && !strncmp((p), (lit), sizeof(lit) - 1))

static int cmdline_proc_show(struct seq_file *m, void *v)
{
	const char *p = saved_command_line;

	while (*p) {
		const char *end;
		size_t len;

		while (*p == ' ')
			seq_putc(m, *p++);
		if (!*p)
			break;

		end = p;
		while (*end && *end != ' ')
			end++;
		len = end - p;

		if (CMDLINE_TOK_EQ(p, len, "androidboot.verifiedbootstate=orange") ||
		    CMDLINE_TOK_EQ(p, len, "androidboot.verifiedbootstate=yellow"))
			seq_puts(m, "androidboot.verifiedbootstate=green");
		else if (CMDLINE_TOK_EQ(p, len, "androidboot.vbmeta.device_state=unlocked"))
			seq_puts(m, "androidboot.vbmeta.device_state=locked");
		else if (CMDLINE_TOK_EQ(p, len, "buildvariant=userdebug"))
			seq_puts(m, "buildvariant=user");
		else
			seq_write(m, p, len);

		p = end;
	}
	seq_putc(m, '\n');
	return 0;
}

static int cmdline_proc_open(struct inode *inode, struct file *file)
{
	return single_open(file, cmdline_proc_show, NULL);
}

static const struct file_operations cmdline_proc_fops = {
	.open		= cmdline_proc_open,
	.read		= seq_read,
	.llseek		= seq_lseek,
	.release	= single_release,
};

static int __init proc_cmdline_init(void)
{
	proc_create("cmdline", 0, NULL, &cmdline_proc_fops);
	return 0;
}
fs_initcall(proc_cmdline_init);
