-- Rust: same keys as C. Inside a cargo project (Cargo.toml above the file) uses cargo,
-- otherwise compiles the single file with rustc (main.rs -> ./main).

local function cargo_root()
    return vim.fs.root(0, "Cargo.toml")
end

local function in_terminal(cmd, cwd)
    vim.cmd("write")
    vim.cmd("botright 15split")
    vim.fn.jobstart(cmd, { term = true, cwd = cwd })
    vim.cmd.startinsert()
end

local function rustc_cmd()
    local src = vim.fn.expand("%:p")
    local bin = vim.fn.expand("%:p:r")
    return string.format("rustc -g %s -o %s", vim.fn.shellescape(src), vim.fn.shellescape(bin)), bin
end

-- compile errors go to the quickfix list (:copen, ]q [q to jump between them)
local function build()
    vim.cmd("write")
    local root = cargo_root()
    if root then
        vim.cmd("compiler cargo")
        vim.opt_local.makeprg = "cargo build --manifest-path " .. vim.fn.shellescape(root .. "/Cargo.toml")
    else
        vim.cmd("compiler rustc")
        vim.opt_local.makeprg = (rustc_cmd())
    end
    vim.cmd("silent make!")
    local errors = vim.tbl_filter(function(e) return e.valid == 1 end, vim.fn.getqflist())
    if #errors > 0 then
        vim.cmd("copen")
    else
        vim.cmd("cclose")
        vim.notify("Build OK")
    end
end

local function run()
    local root = cargo_root()
    if root then
        in_terminal("cargo run", root)
    else
        local cmd, bin = rustc_cmd()
        in_terminal(cmd .. " && " .. vim.fn.shellescape(bin))
    end
end

local function test()
    local root = cargo_root()
    if root then
        in_terminal("cargo test", root)
    else
        local src = vim.fn.expand("%:p")
        local bin = vim.fn.expand("%:p:r") .. "_test"
        in_terminal(string.format("rustc --test %s -o %s && %s",
            vim.fn.shellescape(src), vim.fn.shellescape(bin), vim.fn.shellescape(bin)))
    end
end

local function clippy()
    local root = cargo_root()
    if root then
        in_terminal("cargo clippy", root)
    else
        vim.notify("clippy needs a cargo project (cargo new <name>)", vim.log.levels.WARN)
    end
end

local function debug()
    local root = cargo_root()
    if root then
        local name = vim.fn.fnamemodify(root, ":t")
        in_terminal("cargo build && rust-lldb target/debug/" .. vim.fn.shellescape(name), root)
    else
        local cmd, bin = rustc_cmd()
        in_terminal(cmd .. " && rust-lldb " .. vim.fn.shellescape(bin))
    end
end

vim.keymap.set("n", "<leader>rr", run, { buffer = true, desc = "Rust: run" })
vim.keymap.set("n", "<leader>rb", build, { buffer = true, desc = "Rust: build (errors -> quickfix)" })
vim.keymap.set("n", "<leader>rt", test, { buffer = true, desc = "Rust: test" })
vim.keymap.set("n", "<leader>rc", clippy, { buffer = true, desc = "Rust: clippy lints" })
vim.keymap.set("n", "<leader>rd", debug, { buffer = true, desc = "Rust: debug in rust-lldb" })
