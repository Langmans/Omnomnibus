-- Sound as Wwise, the sound engine of many games, keeps it (.wem), made into what LÖVE plays. The Vorbis kind is an
-- Ogg file with all that can be missed left out: the codebooks are numbers in a list, the packets have no pages.
-- How it was packed was found out by Adam Gashlin, in ww2ogg (https://github.com/hcs64/ww2ogg), of which the list of
-- codebooks is too: vorbis/codebooks.bin, with its license next to it.
-- What is written is as the Vorbis specification has it: https://xiph.org/vorbis/doc/Vorbis_I_spec.html

local floor = math.floor
local VORBIS, OPUS, PLAIN = 0xFFFF, 0x3041, 0xFFFE
-- Opus is always unpacked at this rate.
local OPUS_RATE = 48000
-- What made the file, which every one has to say.
local NAME = "Murgulp"

---A number of so many bytes, the lowest first.
local function Number(data, at, size)
    local n = 0
    for i = size - 1, 0, -1 do
        n = n * 256 + data:byte(at + i)
    end
    return n
end

local function Little(n, size)
    local bytes = {}
    for i = 1, size do
        bytes[i] = string.char(n % 256)
        n = floor(n / 256)
    end
    return table.concat(bytes)
end

---Reads numbers of any count of bits, the lowest first.
---@param data string
---@param at number the byte to begin at
local function Bits(data, at)
    local bits = { left = 0, byte = 0 }
    ---@param count number
    function bits.Read(count)
        local n, place = 0, 1
        while count > 0 do
            if bits.left == 0 then
                bits.byte, bits.left, at = data:byte(at) or error("cut short"), 8, at + 1
            end
            local take = math.min(count, bits.left)
            local cut = 2 ^ take
            n = n + bits.byte % cut * place
            bits.byte, bits.left = floor(bits.byte / cut), bits.left - take
            place, count = place * cut, count - take
        end
        return n
    end
    return bits
end

---Writes them.
local function Writer()
    local bytes, byte, filled = {}, 0, 0
    local writer = {}
    ---@param n number
    ---@param count number
    function writer.Write(n, count)
        while count > 0 do
            local take = math.min(count, 8 - filled)
            local cut = 2 ^ take
            byte = byte + n % cut * 2 ^ filled
            n, filled, count = floor(n / cut), filled + take, count - take
            if filled == 8 then
                bytes[#bytes + 1], byte, filled = string.char(byte), 0, 0
            end
        end
    end
    function writer.Text(text)
        for i = 1, #text do
            writer.Write(text:byte(i), 8)
        end
    end
    function writer.Done()
        if filled > 0 then writer.Write(0, 8 - filled) end
        return table.concat(bytes)
    end
    return writer
end

---How many bits a number takes.
local function Length(n)
    local bits = 0
    while n > 0 do
        n, bits = floor(n / 2), bits + 1
    end
    return bits
end

---How many values a codebook with a lattice has per dimension: the most of which the power still fits.
local function Values(entries, dimensions)
    local n = floor(entries ^ (1 / dimensions))
    while (n + 1) ^ dimensions <= entries do
        n = n + 1
    end
    while n ^ dimensions > entries do
        n = n - 1
    end
    return n
end

---Writes one of the list of codebooks out in full.
---@param out table
---@param codebooks string
---@param id number
local function Codebook(out, codebooks, id)
    local index = Number(codebooks, #codebooks - 3, 4)
    if index + id * 4 + 8 > #codebooks then error("no such codebook") end
    local bits = Bits(codebooks, Number(codebooks, index + id * 4 + 1, 4) + 1)
    local function Copy(count, asCount)
        local n = bits.Read(count)
        out.Write(n, asCount or count)
        return n
    end
    out.Text("BCV")
    local dimensions = Copy(4, 16)
    local entries = Copy(14, 24)
    if Copy(1) == 1 then
        Copy(5)
        local done = 0
        while done < entries do
            done = done + Copy(Length(entries - done))
        end
    else
        local size = bits.Read(3)
        local sparse = Copy(1) == 1
        for _ = 1, entries do
            if not sparse or Copy(1) == 1 then Copy(size, 5) end
        end
    end
    if Copy(1, 4) == 1 then
        Copy(32)
        Copy(32)
        local size = Copy(4) + 1
        Copy(1)
        for _ = 1, Values(entries, dimensions) do
            Copy(size)
        end
    end
end

---The packet that says how to unpack the others.
---@param data string
---@param at number where it begins
---@param channels number
---@param codebooks string
---@return string packet
---@return table<number, boolean> long per mode, from 0
---@return number modeBits how many bits the number of a mode takes
local function Setup(data, at, channels, codebooks)
    local bits, out = Bits(data, at), Writer()
    local function Copy(count)
        local n = bits.Read(count)
        out.Write(n, count)
        return n
    end
    out.Text("\5vorbis")
    local books = Copy(8) + 1
    for _ = 1, books do
        Codebook(out, codebooks, bits.Read(10))
    end
    -- Something about time, which was never used.
    out.Write(0, 6 + 16)
    for _ = 1, Copy(6) + 1 do
        -- Floors, all of kind 1.
        out.Write(1, 16)
        local parts, most, sizes = {}, -1, {}
        for i = 1, Copy(5) do
            parts[i] = Copy(4)
            most = math.max(most, parts[i])
        end
        for class = 0, most do
            sizes[class] = Copy(3) + 1
            local below = Copy(2)
            if below > 0 then Copy(8) end
            for _ = 1, 2 ^ below do
                Copy(8)
            end
        end
        Copy(2)
        local size = Copy(4)
        for _, class in ipairs(parts) do
            for _ = 1, sizes[class] do
                Copy(size)
            end
        end
    end
    for _ = 1, Copy(6) + 1 do
        -- Residues.
        out.Write(bits.Read(2), 16)
        Copy(24)
        Copy(24)
        Copy(24)
        local classes, count = Copy(6) + 1, 0
        Copy(8)
        for _ = 1, classes do
            local passes = Copy(3)
            if Copy(1) == 1 then passes = passes + Copy(5) * 8 end
            while passes > 0 do
                passes, count = floor(passes / 2), count + passes % 2
            end
        end
        for _ = 1, count do
            Copy(8)
        end
    end
    for _ = 1, Copy(6) + 1 do
        -- Mappings.
        out.Write(0, 16)
        local maps = Copy(1) == 1 and Copy(4) + 1 or 1
        if Copy(1) == 1 then
            for _ = 1, Copy(8) + 1 do
                Copy(Length(channels - 1))
                Copy(Length(channels - 1))
            end
        end
        Copy(2)
        if maps > 1 then
            for _ = 1, channels do
                Copy(4)
            end
        end
        for _ = 1, maps do
            Copy(24)
        end
    end
    local long, count = {}, Copy(6) + 1
    for mode = 0, count - 1 do
        long[mode] = Copy(1) == 1
        out.Write(0, 32)
        Copy(8)
    end
    out.Write(1, 1)
    return out.Done(), long, Length(count - 1)
end

---A checksum as only Ogg has it: a CRC with nothing turned round.
---@param bxor fun(a: number, b: number): number
local function Checksums(bxor)
    local function Xor(a, b)
        return bxor(a, b) % 2 ^ 32
    end
    local list = {}
    for i = 0, 255 do
        local n = i * 2 ^ 24
        for _ = 1, 8 do
            n = n >= 2 ^ 31 and Xor(n * 2 % 2 ^ 32, 0x04C11DB7) or n * 2
        end
        list[i] = n
    end
    return function(data)
        local n = 0
        for i = 1, #data do
            n = Xor(n * 256 % 2 ^ 32, list[Xor(floor(n / 2 ^ 24), data:byte(i))])
        end
        return n
    end
end

---The pages of an Ogg file: packets in pieces of 255 bytes, of which the last is shorter.
local function Pages(Checksum)
    local pages, pieces, sizes = {}, {}, {}
    local samples, goesOn = nil, false
    local book = {}
    ---@param last boolean?
    function book.Turn(last)
        local kind = (goesOn and 1 or 0) + (#pages == 0 and 2 or 0) + (last and 4 or 0)
        local place = samples and Little(samples, 8) or ("\255"):rep(8)
        local head = "OggS\0" .. string.char(kind) .. place .. "\1\0\0\0" .. Little(#pages, 4)
        local rest = string.char(#sizes) .. table.concat(sizes) .. table.concat(pieces)
        pages[#pages + 1] = head .. Little(Checksum(head .. "\0\0\0\0" .. rest), 4) .. rest
        pieces, sizes, samples = {}, {}, nil
    end
    ---@param packet string
    ---@param at number the samples until its end
    function book.Add(packet, at)
        for from = 1, #packet + 1, 255 do
            if #sizes == 255 then
                book.Turn()
                goesOn = from > 1
            end
            local piece = packet:sub(from, from + 254)
            pieces[#pieces + 1], sizes[#sizes + 1] = piece, string.char(#piece)
        end
        samples = at
    end
    function book.All()
        return table.concat(pages)
    end
    return book
end

---The Ogg file of what is in a .wem of the Vorbis kind.
---@param data string
---@param format number where what says its kind begins
---@param from number where the packets begin
---@param size number of them all
---@param codebooks string
---@param Checksum fun(data: string): number
---@return string
local function Ogg(data, format, from, size, codebooks, Checksum)
    local channels, rate = Number(data, format + 2, 2), Number(data, format + 4, 4)
    local total = Number(data, format + 0x18, 4)
    local small, large = data:byte(format + 0x40), data:byte(format + 0x41)
    local at, last = from + Number(data, format + 0x2C, 4), from + size
    local book = Pages(Checksum)
    local head = "\1vorbis" .. Little(0, 4) .. string.char(channels) .. Little(rate, 4) .. ("\0"):rep(12)
    book.Add(head .. string.char(small + large * 16) .. "\1", 0)
    book.Turn()
    book.Add("\3vorbis" .. Little(#NAME, 4) .. NAME .. Little(0, 4) .. "\1", 0)
    -- Before each packet is its length, in two bytes.
    local setup = from + Number(data, format + 0x28, 4) + 2
    local packet, long, modeBits = Setup(data, setup, channels, codebooks)
    book.Add(packet, 0)
    book.Turn()
    local samples, before = 0, nil

    ---Whether the packet of which the length is there is of a long block.
    local function IsLong(place)
        return place + 2 < last and Number(data, place, 2) > 0 and long[data:byte(place + 2) % 2 ^ modeBits]
    end
    while at + 2 < last do
        local length = Number(data, at, 2)
        local after = at + 2 + length
        if length == 0 or after > last then error("cut short") end
        -- Left out: that it is sound, and of a long block whether those next to it are long.
        local first, isLong = data:byte(at + 2), IsLong(at)
        local out = Writer()
        out.Write(0, 1)
        out.Write(first, modeBits)
        if isLong then
            out.Write(before == large and 1 or 0, 1)
            out.Write(IsLong(after) and 1 or 0, 1)
        end
        out.Write(floor(first / 2 ^ modeBits), 8 - modeBits)
        out.Text(data:sub(at + 3, after - 1))
        local block = isLong and large or small
        if before then samples = samples + (2 ^ before + 2 ^ block) / 4 end
        book.Add(out.Done(), math.min(samples, total))
        before, at = block, after
    end
    book.Turn(true)
    return book.All()
end

---@param samples string of 16 bits each
local function Wav(samples, channels, rate)
    local format = Little(1, 2) .. Little(channels, 2) .. Little(rate, 4) .. Little(rate * channels * 2, 4)
    format = "WAVEfmt " .. Little(16, 4) .. format .. Little(channels * 2, 2) .. Little(16, 2)
    return "RIFF" .. Little(36 + #samples, 4) .. format .. "data" .. Little(#samples, 4) .. samples
end

---Where each part of the file is, by its name, and how large.
local function Parts(data)
    local parts, at = {}, 13
    if data:sub(1, 4) ~= "RIFF" then error("no sound") end
    while at + 7 <= #data do
        local size = Number(data, at + 4, 4)
        parts[data:sub(at, at + 3)] = { at = at + 8, size = math.min(size, #data - at - 7) }
        at = at + 8 + size + size % 2
    end
    return parts
end

---@param codebooks string
---@param bxor fun(a: number, b: number): number
---@param Unpack fun(packets: string[], channels: number): string of the kind Opus into samples of 16 bits
---@return fun(data: string): string made it stops with an error when nothing can be made of it
return function(codebooks, bxor, Unpack)
    local Checksum = Checksums(bxor)
    return function(data)
        local parts = Parts(data)
        local format, packets = parts["fmt "].at, parts.data
        local kind, channels, rate = Number(data, format, 2), Number(data, format + 2, 2), Number(data, format + 4, 4)
        if kind == VORBIS then return Ogg(data, format, packets.at, packets.size, codebooks, Checksum) end
        if kind == PLAIN then return Wav(data:sub(packets.at, packets.at + packets.size - 1), channels, rate) end
        if kind ~= OPUS then error("an unknown kind of sound") end
        local list, at, sizes = {}, packets.at, parts.seek
        for i = 1, sizes.size / 2 do
            local size = Number(data, sizes.at + i * 2 - 2, 2)
            list[i], at = data:sub(at, at + size - 1), at + size
        end
        return Wav(Unpack(list, channels), channels, OPUS_RATE)
    end
end
