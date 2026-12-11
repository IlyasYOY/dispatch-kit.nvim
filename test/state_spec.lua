local t = require "test.testutil"
require "test.setup"
local state = require "dispatch-kit.state"

t.describe("dispatch-kit repeat state", function()
    t.before_each(function()
        state.clear()
    end)

    t.after_each(function()
        state.clear()
    end)

    t.it("copies stored and returned command specs", function()
        local spec = {
            argv = { "test", "--all" },
            cwd = "/project",
            compiler = "make",
            bufnr = 3,
        }
        state.set("test", spec)
        spec.argv[1] = "changed"

        local stored = state.get "test"
        t.eq({
            argv = { "test", "--all" },
            cwd = "/project",
            compiler = "make",
            bufnr = 3,
        }, stored)

        stored.argv[1] = "changed-again"
        t.eq("test", state.get("test").argv[1])
    end)

    t.it("clears all task state", function()
        state.set("test", { argv = { "test" } })
        state.clear()
        t.eq(nil, state.get "test")
    end)
end)
