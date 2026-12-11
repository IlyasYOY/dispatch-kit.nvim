local t = require "test.testutil"
require "test.setup"
local h = require "test.helpers"
local runner = require "dispatch-kit.runner"

local function has_error(fn, expected)
    t.matches(expected, t.pcall_err(fn), true)
end

t.describe("dispatch-kit runner", function()
    local original_cmd
    local original_notify

    t.before_each(function()
        original_cmd = vim.cmd
        original_notify = vim.notify
        runner.setup("auto", { bang = true, silent = true })
        h.reset_buffers()
    end)

    t.after_each(function()
        vim.cmd = original_cmd
        vim.notify = original_notify
        pcall(vim.api.nvim_del_user_command, "Dispatch")
        runner.setup("auto", { bang = true, silent = true })
        h.reset_buffers()
    end)

    t.it("shell-escapes structured argv", function()
        t.eq(
            "'test' 'a b' '$HOME;true'",
            runner.shell_join { "test", "a b", "$HOME;true" }
        )
    end)

    t.it("rejects malformed command results", function()
        local messages = {}
        vim.notify = function(message)
            messages[#messages + 1] = message
        end
        t.eq(false, runner.run "invalid")
        t.eq(false, runner.run { argv = {} })
        t.eq(false, runner.run { argv = { "" } })
        t.eq(
            false,
            runner.run {
                argv = { "true" },
                compiler = "bad compiler",
            }
        )
        t.ok((messages[1]:find("table with argv", 1, true)))
        t.ok((messages[2]:find("must not be empty", 1, true)))
        t.ok((messages[3]:find("non-empty string", 1, true)))
        t.ok((messages[4]:find("compiler", 1, true)))
    end)

    t.it("uses Dispatch when selected", function()
        local received
        vim.api.nvim_create_user_command("Dispatch", function(opts)
            received = opts.args
        end, { nargs = "*" })
        runner.setup "dispatch"
        t.eq(
            true,
            runner.run {
                argv = { "printf", "%s", "a b;$HOME" },
                cwd = h.work "project with spaces",
                compiler = "make",
            }
        )
        t.ok((received:find("-compiler=make", 1, true)))
        t.ok((received:find("-dir=", 1, true)))
        t.ok((received:find("'a b;$HOME'", 1, true)))
    end)

    t.it("reports unavailable Dispatch without loading it", function()
        local message
        vim.notify = function(value)
            message = value
        end
        runner.setup "dispatch"
        t.eq(false, runner.run { argv = { "true" } })
        t.ok((message:find(":Dispatch is unavailable", 1, true)))
    end)

    t.it("builds every configured make command form", function()
        local bufnr = h.buffer("text", h.work "make-command.txt")

        local function capture(options)
            runner.setup("makeprg", options)
            local command
            vim.cmd = function(value)
                command = value
            end
            t.eq(true, runner.run { argv = { "true" }, bufnr = bufnr })
            vim.cmd = original_cmd
            return command
        end

        t.eq("silent make!", capture { bang = true, silent = true })
        t.eq("make", capture { bang = false, silent = false })
        t.eq("make!", capture { bang = true, silent = false })
        t.eq("silent make", capture { bang = false, silent = true })
    end)

    t.it("restores local compiler options after makeprg", function()
        local bufnr = h.buffer("text", h.work "fallback.txt")
        vim.bo[bufnr].makeprg = "original-command"
        vim.bo[bufnr].errorformat = "%f:%l:%m"
        vim.b[bufnr].current_compiler = "original"
        runner.setup("makeprg", { bang = true, silent = true })

        t.eq(
            true,
            runner.run {
                argv = { "printf", "ok" },
                bufnr = bufnr,
            }
        )

        t.eq("original-command", vim.bo[bufnr].makeprg)
        t.eq("%f:%l:%m", vim.bo[bufnr].errorformat)
        t.eq("original", vim.b[bufnr].current_compiler)
    end)

    t.it("validates backend names", function()
        has_error(function()
            runner.setup "invalid"
        end, "invalid backend")
    end)
end)
