local t = require "test.testutil"
require "test.setup"
local config = require "dispatch-kit.config"

local function has_error(fn, expected)
    t.matches(expected, t.pcall_err(fn), true)
end

t.describe("dispatch-kit config", function()
    t.it("resolves dependency-free defaults", function()
        t.eq({
            backend = "auto",
            makeprg = { bang = true, silent = true },
            tasks = {},
        }, config.resolve())
    end)

    t.it("keeps custom tasks and expands enabled adapters", function()
        local custom = {
            id = "custom",
            filetypes = { "text" },
            actions = {
                {
                    name = "CustomTask",
                    desc = "custom task",
                    command = { argv = { "true" } },
                },
            },
        }
        local resolved = config.resolve {
            tasks = { custom },
            adapters = {
                python = true,
                proto = true,
            },
        }
        t.eq("custom", resolved.tasks[1].id)
        t.ok(#resolved.tasks > 2)
    end)

    t.it("resolves makeprg options independently", function()
        t.eq(
            { bang = false, silent = true },
            config.resolve({ makeprg = { bang = false } }).makeprg
        )
        t.eq(
            { bang = true, silent = false },
            config.resolve({ makeprg = { silent = false } }).makeprg
        )
    end)

    t.it("rejects unknown and malformed options", function()
        has_error(function()
            config.resolve { unknown = true }
        end, "unknown setup option")
        has_error(function()
            config.resolve { makeprg = false }
        end, "makeprg must be a table")
        has_error(function()
            config.resolve { makeprg = { other = true } }
        end, "unknown makeprg option")
        has_error(function()
            config.resolve { adapters = { unknown = true } }
        end, "unknown adapter")
        has_error(function()
            config.resolve { adapters = { go = "yes" } }
        end, "must be true or a table")
    end)
end)
