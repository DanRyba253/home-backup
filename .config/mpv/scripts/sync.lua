local utils = require 'mp.utils'
local options = require 'mp.options'
local unix = require('socket.unix')

-- get the socket to connect to
local opts = {socket = "", timediff = 0}
options.read_options(opts, "sync")
if opts.socket == "" then return end

-- establish connection
local client = assert(unix.stream())
local ok, err = client:connect(opts.socket)
if not ok then
    print("Failed to connect to socket:", err)
    return
end

-- utility functions
local function send_command(cmd_table)
    local json = utils.format_json({command = cmd_table})
    client:send(json .. "\n")
end

local time_diff = opts.timediff
local function send_seek()
    local new_pos = mp.get_property_number("time-pos/full")
    new_pos = new_pos + time_diff
    send_command({"seek", new_pos, "absolute+exact"})
end

-- send command to pause/unpause
mp.observe_property("pause", "bool", function(_, value)
    send_command({"set_property", "pause", value})
end)

-- send commands to seek 1 per second
local should_send_seek = false
mp.register_event("seek", function()
    should_send_seek = true
end)
mp.add_periodic_timer(1, function()
    if should_send_seek then
        send_seek()
        should_send_seek = false
    end
end)

-- close connection on shutdown
mp.register_event("shutdown", function()
    client:close()
end)

-- keybindings to control time_diff
mp.add_key_binding("KP_ADD", "sync_seek_forward_1", function()
    time_diff = time_diff + 1
    send_seek()
end)

mp.add_key_binding("KP_SUBTRACT", "sync_seek_backward_1", function()
    time_diff = time_diff - 1
    send_seek()
end)

mp.add_key_binding("Shift+KP_ADD", "sync_seek_forward_10", function()
    time_diff = time_diff + 10
    send_seek()
end)

mp.add_key_binding("Shift+KP_SUBTRACT", "sync_seek_backward_10", function()
    time_diff = time_diff - 10
    send_seek()
end)
