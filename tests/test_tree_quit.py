import os
import shutil
import subprocess
import tempfile
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]


@unittest.skipUnless(shutil.which('nvim'), 'Neovim is not installed')
class TreeQuitTest(unittest.TestCase):
    def run_editor(self, command, modified=False, split=False):
        with tempfile.TemporaryDirectory() as directory:
            root = Path(directory)
            file = root / 'file.txt'
            file.write_text('original\n')
            script = root / 'test.lua'
            script.write_text('''
vim.opt.rtp:prepend(vim.env.TEST_CONFIG)
for _, path in ipairs(vim.fn.glob(vim.fn.stdpath('data') .. '/site/pack/*/opt/nvim-tree.lua', false, true)) do
    vim.opt.rtp:append(path)
end
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1
vim.g.arcadia_lsp_disabled = true
vim.cmd.cd(vim.env.TEST_DIR)
require('plugins.configs.tree')
vim.cmd.edit(vim.env.TEST_DIR .. '/file.txt')
local original = vim.api.nvim_get_current_win()
require('nvim-tree.api').tree.open()
vim.api.nvim_set_current_win(original)
if vim.env.TEST_SPLIT == '1' then vim.cmd.vsplit() end
if vim.env.TEST_MODIFIED == '1' then vim.api.nvim_buf_set_lines(0, 0, -1, false, {'changed'}) end
local ok = pcall(vim.cmd, vim.env.TEST_COMMAND)
if vim.env.TEST_SPLIT == '1' then
    assert(ok)
    assert(require('nvim-tree.api').tree.is_visible())
elseif vim.env.TEST_COMMAND == 'q' and vim.env.TEST_MODIFIED == '1' then
    assert(not ok, 'unsaved edits were discarded')
    assert(vim.bo.modified)
else
    error('quit left Neovim running with the tree')
end
vim.cmd('qa!')
''')
            result = subprocess.run(
                ['nvim', '--headless', '-u', 'NONE', '-l', str(script)],
                env={**os.environ, 'TEST_CONFIG': str(ROOT), 'TEST_DIR': directory,
                     'TEST_COMMAND': command, 'TEST_MODIFIED': str(int(modified)), 'TEST_SPLIT': str(int(split))},
                text=True, capture_output=True, timeout=10,
            )
            self.assertEqual(result.returncode, 0, result.stdout + result.stderr)
            self.assertEqual(file.read_text(), 'changed\n' if command in ('wq', 'x') and modified else 'original\n')

    def test_exit_commands(self):
        for command, modified in [('q', False), ('q!', True), ('wq', True), ('x', True)]:
            with self.subTest(command=command):
                self.run_editor(command, modified)

    def test_unsaved_changes_are_protected(self):
        self.run_editor('q', modified=True)

    def test_tree_stays_with_other_editing_windows(self):
        self.run_editor('q', split=True)


if __name__ == '__main__':
    unittest.main()
