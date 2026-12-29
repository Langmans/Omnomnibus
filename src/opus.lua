-- Unpacks sound in Opus with the decoder that comes with Windows (Media Foundation), as LÖVE has none:
-- https://learn.microsoft.com/en-us/windows/win32/medfound/opus-audio-decoder
-- Elsewhere there is none, and this gives nothing.

local ffi = require("ffi")

ffi.cdef([[
typedef struct { uint32_t a; uint16_t b, c; uint8_t d[8]; } MurgulpGuid;
typedef struct MurgulpCom { void **methods; } MurgulpCom;
typedef struct { uint32_t stream; MurgulpCom *sample; uint32_t status; MurgulpCom *events; } MurgulpOutput;
typedef struct { uint32_t flags, size, alignment; } MurgulpOutputInfo;
int32_t CoInitializeEx(void *, uint32_t);
int32_t CoCreateInstance(const MurgulpGuid *, void *, uint32_t, const MurgulpGuid *, MurgulpCom **);
int32_t MFStartup(uint32_t, uint32_t);
int32_t MFCreateMediaType(MurgulpCom **);
int32_t MFCreateSample(MurgulpCom **);
int32_t MFCreateMemoryBuffer(uint32_t, MurgulpCom **);
]])

---@param text string as in the documentation, without the lines between
local function Guid(text)
    local guid = ffi.new("MurgulpGuid")
    guid.a, guid.b, guid.c = tonumber(text:sub(1, 8), 16), tonumber(text:sub(9, 12), 16), tonumber(text:sub(13, 16), 16)
    for i = 0, 7 do
        guid.d[i] = tonumber(text:sub(17 + i * 2, 18 + i * 2), 16)
    end
    return guid
end

local DECODER = Guid("63e17c102d434c428fe38d8b63e46a6a")
local TRANSFORM = Guid("bf94c1215b054e6f8000ba598961414d")
local AUDIO, OPUS = Guid("7364756100000010800000aa00389b71"), Guid("0000704f00000010800000aa00389b71")
local MAJOR, SUB = Guid("48eba18ef8c94687bf110a74c9f96a8f"), Guid("f7e34c9a42e84714b74bcb29d72c35e5")
local CHANNELS, RATE = Guid("37e48bf5645e4c5b89deada9e29b696a"), Guid("5faeeae702904c319e8ac534f68d9dba")
local MF_VERSION, MULTITHREADED, IN_PROCESS = 0x20070, 0, 1
local NEED_MORE = -1072861838 -- 0xC00D6D72
local DRAIN, BEGIN = 1, 0x10000000

---@type table<string, table> the kinds of method, each made once: LuaJIT keeps them all, and has room for so many
local kinds = {}

---Calls a method of a COM object by its place in its table.
---@param object table
---@param place number
---@param kind string what it takes and gives, in C
local function Call(object, place, kind, ...)
    kinds[kind] = kinds[kind] or ffi.typeof(kind)
    return ffi.cast(kinds[kind], object.methods[place])(object, ...)
end
local function Check(result)
    if result < 0 then error(("%08x"):format(result % 2 ^ 32), 2) end
end
local function Release(object)
    Call(object, 2, "uint32_t (__stdcall *)(void *)")
end
local function SetNumber(object, key, value)
    Check(Call(object, 21, "int32_t (__stdcall *)(void *, const MurgulpGuid *, uint32_t)", key, value))
end
local function SetGuid(object, key, value)
    Check(Call(object, 24, "int32_t (__stdcall *)(void *, const MurgulpGuid *, const MurgulpGuid *)", key, value))
end

local ole, platform

local function Sample(size)
    local out = ffi.new("MurgulpCom *[1]")
    Check(platform.MFCreateSample(out))
    local sample = out[0]
    Check(platform.MFCreateMemoryBuffer(size, out))
    local buffer = out[0]
    Check(Call(sample, 42, "int32_t (__stdcall *)(void *, void *)", buffer))
    return sample, buffer
end

---@param packets string[]
---@param channels number
---@return string samples of 16 bits, 48000 a second, the channels in turn
return function(packets, channels)
    if not ole then
        ole, platform = ffi.load("ole32"), ffi.load("mfplat")
        ole.CoInitializeEx(nil, MULTITHREADED)
        Check(platform.MFStartup(MF_VERSION, 0))
    end
    local out = ffi.new("MurgulpCom *[1]")
    Check(ole.CoCreateInstance(DECODER, nil, IN_PROCESS, TRANSFORM, out))
    local decoder = out[0]
    Check(platform.MFCreateMediaType(out))
    local input = out[0]
    SetGuid(input, MAJOR, AUDIO)
    SetGuid(input, SUB, OPUS)
    SetNumber(input, CHANNELS, channels)
    SetNumber(input, RATE, 48000)
    local SET = "int32_t (__stdcall *)(void *, uint32_t, void *, uint32_t)"
    Check(Call(decoder, 15, SET, 0, input, 0))
    Release(input)
    -- What comes out is numbers from -1 to 1 (floats); the decoder has no other kind.
    Check(Call(decoder, 14, "int32_t (__stdcall *)(void *, uint32_t, uint32_t, MurgulpCom **)", 0, 0, out))
    local output = out[0]
    Check(Call(decoder, 16, SET, 0, output, 0))
    Release(output)
    local info = ffi.new("MurgulpOutputInfo")
    Check(Call(decoder, 7, "int32_t (__stdcall *)(void *, uint32_t, MurgulpOutputInfo *)", 0, info))
    local parts = {}
    local data, length = ffi.new("uint8_t *[1]"), ffi.new("uint32_t[1]")
    local LOCK = "int32_t (__stdcall *)(void *, uint8_t **, uint32_t *, uint32_t *)"
    local function Take()
        while true do
            local sample, buffer = Sample(math.max(info.size, 5760 * 4 * channels))
            local output, status = ffi.new("MurgulpOutput[1]"), ffi.new("uint32_t[1]")
            output[0].sample = sample
            local result = Call(
                decoder,
                25,
                "int32_t (__stdcall *)(void *, uint32_t, uint32_t, MurgulpOutput *, uint32_t *)",
                0,
                1,
                output,
                status
            )
            if result >= 0 then
                Check(Call(buffer, 3, LOCK, data, nil, length))
                local count = length[0] / 4
                local from, to = ffi.cast("float *", data[0]), ffi.new("int16_t[?]", count)
                for i = 0, count - 1 do
                    to[i] = math.max(-1, math.min(1, from[i])) * 32767
                end
                parts[#parts + 1] = ffi.string(to, count * 2)
                Call(buffer, 4, "int32_t (__stdcall *)(void *)")
            end
            Release(buffer)
            Release(sample)
            if result == NEED_MORE then return end
            Check(result)
        end
    end
    local MESSAGE = "int32_t (__stdcall *)(void *, uint32_t, uintptr_t)"
    Check(Call(decoder, 23, MESSAGE, BEGIN, 0))
    for i, packet in ipairs(packets) do
        local sample, buffer = Sample(#packet)
        Check(Call(buffer, 3, LOCK, data, nil, nil))
        ffi.copy(data[0], packet, #packet)
        Call(buffer, 4, "int32_t (__stdcall *)(void *)")
        Call(buffer, 6, "int32_t (__stdcall *)(void *, uint32_t)", #packet)
        Call(sample, 36, "int32_t (__stdcall *)(void *, int64_t)", (i - 1) * 200000)
        Check(Call(decoder, 24, "int32_t (__stdcall *)(void *, uint32_t, void *, uint32_t)", 0, sample, 0))
        Release(buffer)
        Release(sample)
        Take()
    end
    Check(Call(decoder, 23, MESSAGE, DRAIN, 0))
    Take()
    Release(decoder)
    return table.concat(parts)
end
