-- Record OUT port writes for the serial-out task.
-- z88dk-ticks calls io_out(port, value, cycles). Return -1 so the
-- emulator still treats the OUT as unhandled (no wait states).

local path = os.getenv("OPTSHAPE_IO_LOG")
local out = assert(io.open(path, "w"))

function io_out(port, value, cycles)
    -- port is the 16-bit address ticks observed. Immediate OUT (n), A
    -- places A on the high byte. OUTI / OTIR place the post-decrement
    -- B there. The programmed port is the low 8 bits either way.
    out:write(string.format("%d %d\n", port, value))
    out:flush()
    return -1
end
