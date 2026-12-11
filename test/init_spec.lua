local t = require "test.testutil"
require "test.setup"
local dispatch_kit = require "dispatch-kit"
local h = require "test.helpers"

local function has_error(fn, expected)
    t.matches(expected, t.pcall_err(fn), true)
end

t.describe("dispatch-kit setup", function()
    t.after_each(function()
        dispatch_kit.setup {}
        h.reset_buffers()
    end)

    t.it("attaches matching buffers that are already loaded", function()
        h.reset_buffers()
        local bufnr = h.buffer("sample", h.work "loaded.sample")
        dispatch_kit.setup {
            tasks = { h.task { argv = { "true" } } },
        }
        t.neq(nil, vim.api.nvim_buf_get_commands(bufnr, {}).SampleTestAll)
    end)

    t.it("rejects invalid backend configuration", function()
        has_error(function()
            dispatch_kit.setup { backend = "invalid" }
        end, "invalid backend")
    end)
end)
