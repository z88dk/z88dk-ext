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

-- sm83 has no OUT. ldh (0xD0),a and ld (0xFFD0),a both store at
-- 0xFF00+0xD0. Log that address and return -1 so the write still
-- lands. Every other store stays quiet, including image load.
function memory_write(addr, value, kind, cycles)
    if addr == 0xFFD0 then
        out:write(string.format("%d %d\n", addr, value))
        out:flush()
    end
    return -1
end
