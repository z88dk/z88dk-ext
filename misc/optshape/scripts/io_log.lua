-- Record OUT port writes for the serial-out task.
-- z88dk-ticks calls io_out(port, value, cycles). Return -1 so the
-- emulator still treats the OUT as unhandled (no wait states).

local path = os.getenv("OPTSHAPE_IO_LOG")
local out = assert(io.open(path, "w"))

function io_out(port, value, cycles)
    -- port is the 16-bit address ticks observed. OUT (n), A places B
    -- on the high byte, so the programmed port is the low 8 bits.
    out:write(string.format("%d %d\n", port, value))
    out:flush()
    return -1
end
