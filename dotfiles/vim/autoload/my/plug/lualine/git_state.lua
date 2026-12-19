-- Reads the state of a Git repository for the lualine statusline, cheaply enough to call on
-- every redraw.

local uv = vim.uv

local M = {}

-- How long ahead/behind counts are reused before git is run again. A change of HEAD refreshes
-- them regardless, so this only delays changes that leave HEAD as is, such as a fetch.
local SYNC_TTL_MS = 5000

-- How long M.get reuses its last result, so that the statusline components rendered in one
-- redraw read the files only once.
local STATE_TTL_MS = 200

-- In-progress operations, most specific first, keyed by the marker git creates while running
-- them under the Git directory.
local ACTIONS = {
    {'rebase-merge/interactive', 'rebase-i'},
    {'rebase-merge', 'rebase'},
    {'rebase-apply/applying', 'am'},
    {'rebase-apply', 'rebase'},
    {'MERGE_HEAD', 'merge'},
    {'CHERRY_PICK_HEAD', 'cherry-pick'},
    {'REVERT_HEAD', 'revert'},
    {'BISECT_LOG', 'bisect'},
}

local function join(...)
    return table.concat({...}, '/')
end

local function read_if_exists(file)
    local f = io.open(file, 'r')
    if not f then
        return nil
    end
    local content = f:read('*a')
    f:close()
    return vim.trim(content)
end

local function exists(file)
    return uv.fs_stat(file) ~= nil
end

local function strip_branch_prefix(ref)
    return (ref:gsub('^refs/heads/', ''))
end

-- Returns the Git directory of the repository containing dir, following the `gitdir:` pointer
-- of linked worktrees and submodules. Returns nil outside a repository.
local function find_git_dir(dir)
    while true do
        local dot_git = join(dir, '.git')
        local stat = uv.fs_stat(dot_git)
        if stat and stat.type == 'directory' then
            return dot_git
        end
        if stat and stat.type == 'file' then
            local content = read_if_exists(dot_git) or ''
            local pointer = content:match('gitdir:%s*([^\n]+)')
            if not pointer then
                return nil
            end
            pointer = vim.trim(pointer)
            if pointer:sub(1, 1) ~= '/' then
                pointer = vim.fs.normalize(join(dir, pointer))
            end
            return pointer
        end

        local parent = vim.fs.dirname(dir)
        if parent == dir then
            return nil
        end
        dir = parent
    end
end

-- Returns the branch name the content of HEAD points to, or the short commit hash when HEAD is
-- detached, like the shell prompt does.
local function branch_from_head(head)
    local ref = head:match('^ref:%s*(.+)$')
    return ref and strip_branch_prefix(vim.trim(ref)) or head:sub(1, 7)
end

-- Returns the name of the operation in progress (e.g. 'rebase'), or '' when there is none.
local function current_action(git_dir)
    for _, action in ipairs(ACTIONS) do
        if exists(join(git_dir, action[1])) then
            return action[2]
        end
    end
    return ''
end

-- Returns the branch being rebased, which HEAD no longer names because a rebase leaves it
-- detached.
local function rebase_branch(git_dir)
    local name = read_if_exists(join(git_dir, 'rebase-merge', 'head-name'))
        or read_if_exists(join(git_dir, 'rebase-apply', 'head-name'))
    return name and strip_branch_prefix(name) or nil
end

local NO_UPSTREAM = {upstream = false, ahead = 0, behind = 0}

-- git_dir -> {head, sync, checked_at, running}
local sync_cache = {}

-- Counts the commits ahead of and behind the upstream in the background and stores them in
-- sync_cache. Only local refs are read, so this never touches the network.
local function refresh_sync(git_dir, cwd, head)
    local entry = sync_cache[git_dir]
    entry.running = true
    vim.system(
        {'git', 'rev-list', '--left-right', '--count', '@{upstream}...HEAD'},
        {cwd = cwd, text = true},
        function(result)
            local sync = NO_UPSTREAM
            if result.code == 0 then
                local behind, ahead = result.stdout:match('(%d+)%s+(%d+)')
                if behind then
                    sync = {upstream = true, ahead = tonumber(ahead), behind = tonumber(behind)}
                end
            end
            entry.head = head
            entry.sync = sync
            entry.checked_at = uv.now()
            entry.running = false
        end
    )
end

-- Returns the latest known ahead/behind counts, starting a refresh when they are stale. Until
-- the first refresh finishes, it reports no upstream.
local function sync_state(git_dir, cwd, head)
    local entry = sync_cache[git_dir]
    if not entry then
        entry = {sync = NO_UPSTREAM, checked_at = 0, running = false}
        sync_cache[git_dir] = entry
    end

    local stale = entry.head ~= head or uv.now() - entry.checked_at >= SYNC_TTL_MS
    if stale and not entry.running then
        refresh_sync(git_dir, cwd, head)
    end
    return entry.sync
end

-- Reads the state M.get returns, without the memoization.
local function read_state(cwd)
    local git_dir = find_git_dir(cwd)
    if not git_dir then
        return nil
    end

    local head = read_if_exists(join(git_dir, 'HEAD'))
    if not head then
        return nil
    end

    -- Read the branch and the operation straight from files instead of running git, so that a
    -- change made anywhere shows up on the next call without the cost of a process.
    local action = current_action(git_dir)
    local branch = (action ~= '' and rebase_branch(git_dir)) or branch_from_head(head)
    local sync = sync_state(git_dir, cwd, head)

    return {
        branch = branch,
        action = action,
        upstream = sync.upstream,
        ahead = sync.ahead,
        behind = sync.behind,
    }
end

-- The last result of M.get.
local memo = {cwd = nil, state = nil, at = -math.huge}

-- Returns {branch, action, upstream, ahead, behind} for the repository containing cwd, or nil
-- when cwd is not inside one. ahead/behind are updated in the background, so they can lag
-- behind the repository for a while.
function M.get(cwd)
    local now = uv.now()
    if memo.cwd == cwd and now - memo.at < STATE_TTL_MS then
        return memo.state
    end

    -- Treat a failed read as being outside a repository, because a repository being rewritten
    -- under us (rebase, clone, delete) can fail any of the reads.
    local ok, state = pcall(read_state, cwd)
    memo = {cwd = cwd, state = ok and state or nil, at = now}
    return memo.state
end

return M
