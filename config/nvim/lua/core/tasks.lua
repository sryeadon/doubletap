local M = {}

local api = vim.api
local active = {}
local last_buffer = nil

function M.run(cmd, opts)
    opts = opts or {}

    local cwd = opts.cwd or vim.fn.getcwd()
    local name = opts.name or cmd[1]

    -- Create output panel
    vim.cmd("botright 12new")

    local buf = api.nvim_get_current_buf()
    local win = api.nvim_get_current_win()

    last_buffer = buf

    vim.bo[buf].bufhidden = "hide"
    vim.bo[buf].swapfile = false

    vim.wo[win].number = false
    vim.wo[win].relativenumber = false
    vim.wo[win].signcolumn = "no"

    local started = vim.uv.hrtime()

    -- Spawn asyncronous terminal process
    local job = vim.fn.jobstart(cmd, {
        cwd = cwd,
        term = true,

        on_exit = function(id, code)
            local elapsed =
                (vim.uv.hrtime() - started) / 1e9

            vim.schedule(function()
                active[id] = nil

                local message = string.format(
                    "%s: exit %d (%.2fs)",
                    name,
                    code,
                    elapsed
                )

                vim.notify(
                    message,
                    code == 0
                        and vim.log.levels.INFO
                        or vim.log.levels.ERROR
                )
            end)
        end,
    })

    if job <= 0 then
        vim.notify(
            "Failed to start " .. name,
            vim.log.levels.ERROR
        )
        return
    end

    active[job] = {
        name = name,
        buffer = buf,
        cwd = cwd,
    }

    vim.notify("Started: " .. name)

    -- Return focus to source window
    vim.cmd("wincmd p")

    return job
end

function M.show()
    if not last_buffer
        or not api.nvim_buf_is_valid(last_buffer)
    then
        vim.notify("No task output available")
        return
    end

    local win = vim.fn.bufwinid(last_buffer)

    if win ~= -1 then
        api.nvim_set_current_win(win)
        return
    end

    vim.cmd("botright 12split")
    api.nvim_win_set_buf(0, last_buffer)
end

function M.list()
    vim.print(active)
end

function M.stop(job)
    if active[job] then
        vim.fn.jobstop(job)
    end
end

api.nvim_create_user_command("Run", function(args)
    M.run({
        vim.o.shell,
        "-c",
        args.args,
    })
end, {
    nargs = "+",
    complete = "shellcmd",
})

api.nvim_create_user_command("TaskList", function()
    M.list()
end, {})

api.nvim_create_user_command("TaskOutput", function()
    M.show()
end, {})

api.nvim_create_user_command("TaskStop", function(args)
    M.stop(tonumber(args.args))
end, {
    nargs = 1,
})

return M
