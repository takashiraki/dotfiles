-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

-- Mutagen: カレントディレクトリに mutagen.yml があれば起動時に `mutagen project start`、
-- 終了時に `mutagen project terminate` を自動実行する。
-- (`mutagen project` に "stop" というサブコマンドは存在しない。誤って "stop" を指定すると
--  ヘルプが表示されて exit code 0 で返るため、一見成功したように見えてセッションが残り続ける。)
-- このファイルは VeryLazy (VimEnterより後) で読まれるため、起動チェックはここで直接行う。
-- Docker Compose: カレントディレクトリに compose.yaml (または docker-compose.yml) があれば
-- 起動時に `docker compose up -d` を非同期実行する。
-- (phpactor/php-cs-fixer は docker compose exec 経由で動くため、php コンテナが
--  起動していないと LSP が即座に落ちる/フォーマッタが失敗する。終了時の自動停止はしない
--  -- DB データや他プロセスを不用意に落とさないため。)
do
  local compose_root = vim.fn.getcwd()
  local has_compose = vim.fn.filereadable(compose_root .. "/compose.yaml") == 1
    or vim.fn.filereadable(compose_root .. "/compose.yml") == 1
    or vim.fn.filereadable(compose_root .. "/docker-compose.yml") == 1
    or vim.fn.filereadable(compose_root .. "/docker-compose.yaml") == 1

  if has_compose then
    vim.system({ "docker", "compose", "up", "-d" }, { cwd = compose_root }, function(res)
      if res.code ~= 0 then
        vim.schedule(function()
          vim.notify("docker compose up failed: " .. (res.stderr or ""), vim.log.levels.WARN)
        end)
      end
    end)
  end
end

if vim.fn.filereadable(vim.fn.getcwd() .. "/mutagen.yml") == 1 then
  local root = vim.fn.getcwd()

  vim.system({ "mutagen", "project", "start" }, { cwd = root }, function(res)
    if res.code ~= 0 then
      vim.schedule(function()
        vim.notify("mutagen project start failed: " .. (res.stderr or ""), vim.log.levels.WARN)
      end)
    end
  end)

  vim.api.nvim_create_autocmd("VimLeavePre", {
    desc = "mutagen project terminate on exit",
    callback = function()
      vim.system({ "mutagen", "project", "terminate" }, { cwd = root }):wait()
    end,
  })
end
