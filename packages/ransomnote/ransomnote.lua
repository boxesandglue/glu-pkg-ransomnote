--- Text as if cut out of newspapers and glued on.
---
--- Every letter in another font, size and color. For invitations to the
--- office party, reminders about the coffee fund and other occasions
--- where you would rather stay anonymous.
---
--- ## Usage
---
--- ```yaml
--- use: ransomnote
--- ```
---
--- The short name is up to the document, in its companion file or in a
--- Lua block:
---
--- ```lua
--- cutout = ransomnote.cutout
--- ```
---
--- ## Calls
---
--- In running text, in the middle of a sentence:
---
--- ```markdown
--- Bring {= cutout("1 million dollars") =} in cash.
--- ```
---
--- A whole note: two Lua blocks take the Markdown text between them and
--- pass it to `note()`, paragraphs separated by blank lines. The text must
--- be plain, without Markdown markup:
---
--- ````markdown
--- ```{lua}
--- startrecording()
--- ```
---
--- We have your hamster.
---
--- Leave the cookies under the stairs by Friday.
---
--- ```{lua}
--- return ransomnote.note(stoprecording())
--- ```
--- ````
---
--- ## Options
---
--- In the front matter:
---
--- ```yaml
--- ransomnote:
---   seed: 1          # another number, other cutouts
---   colorful: false  # newspaper only, without colorful magazine pages
--- ```
---
--- ## Randomness
---
--- How a text looks depends on the text itself and on the seed only:
--- every run gives the same PDF, and the same sentence looks the same in
--- two places, as if photocopied.
---
--- ## Accessibility (PDF/UA)
---
--- Every letter is real text in a span of its own, only its look
--- changes. Upper and lower case are changed by `text-transform` in the
--- CSS, so screen readers read the text as it is written in the
--- document. A document with cutouts passes the PDF/UA checks. When
--- copying from the PDF, some programs guess spaces into the gaps
--- between the cutouts ("ha ms te r"). For humans reading remains a
--- challenge, which is the point.

local name = ...

local opt = _frontmatter[name] or {}
local seed = tonumber(opt.seed) or 1
local colorful = opt.colorful ~= false

local function escape(s)
    return (tostring(s):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"):gsub('"', "&quot;"))
end

-- Park-Miller as in coffeestain: 16807 x mod (2^31 - 1), exact as a
-- floating point number too.
local function random(start)
    local x = start % 2147483646 + 1
    local function step()
        x = (x * 16807) % 2147483647
        return x / 2147483647
    end
    for _ = 1, 5 do step() end
    return function(a, b)
        local r = step()
        if a then return a + (b - a) * r end
        return r
    end
end

local function hash(s)
    local h = seed * 7919 % 2147483647
    for i = 1, #s do h = (h * 31 + s:byte(i)) % 2147483647 end
    return h
end

local function pick(rnd, list)
    return list[math.floor(rnd() * #list) + 1]
end

-- Paper and ink. Newsprint is more common than the colorful pages of
-- magazines.
local newspaper = {
    { "#f7f4ea", "#111111" }, { "#ece6d6", "#111111" }, { "#faf8f2", "#222222" },
    { "#e3ddd0", "#1a1a1a" }, { "#111111", "#f7f4ea" },
}
local magazine = {
    { "#c8102e", "#ffffff" }, { "#f2c400", "#111111" }, { "#1d4e89", "#ffffff" },
    { "#f4a6c0", "#111111" }, { "#2e7d32", "#ffffff" }, { "#ffffff", "#c8102e" },
    { "#ff7a00", "#111111" },
}

local fonts = { "serif", "serif", "sans-serif", "sans-serif", "monospace" }
local cases = { "none", "none", "uppercase", "uppercase", "lowercase" }

local function letter(rnd, c)
    local paper = (colorful and rnd() < 0.3) and pick(rnd, magazine) or pick(rnd, newspaper)
    local style = {
        "font-family: " .. pick(rnd, fonts),
        "font-weight: " .. (rnd() < 0.5 and "700" or "400"),
        "font-style: " .. (rnd() < 0.25 and "italic" or "normal"),
        string.format("font-size: %.2fem", rnd(0.9, 1.55)),
        "text-transform: " .. pick(rnd, cases),
        "background-color: " .. paper[1],
        "color: " .. paper[2],
        string.format("vertical-align: %.2fem", rnd(-0.18, 0.22)),
        string.format("padding-left: %.2fem", rnd(0.06, 0.18)),
        string.format("padding-right: %.2fem", rnd(0.06, 0.18)),
        string.format("padding-top: %.2fem", rnd(0.02, 0.14)),
        string.format("padding-bottom: %.2fem", rnd(0.02, 0.14)),
        string.format("transform: rotate(%.1fdeg)", rnd(-8, 8)),
    }
    return '<span class="rn-letter" style="' .. table.concat(style, "; ") .. '">' .. escape(c) .. '</span>'
end

local M = {}

-- A text as cutouts. Words are not broken, a normal space stays between
-- the words as a place to break the line.
function M.cutout(text)
    text = tostring(text or "")
    local rnd = random(hash(text))
    local words = {}
    for word in text:gmatch("%S+") do
        local l = {}
        for c in word:gmatch("[\0-\127\194-\244][\128-\191]*") do
            l[#l + 1] = letter(rnd, c)
        end
        words[#words + 1] = '<span class="rn-word">' .. table.concat(l) .. '</span>'
    end
    return '<span class="ransomnote">' .. table.concat(words, " ") .. '</span>'
end

-- A whole note: paragraphs separated by blank lines, every paragraph a
-- <p> of cutouts.
function M.note(text)
    local paragraphs = {}
    text = tostring(text or ""):gsub("\r\n", "\n")
    for paragraph in (text .. "\n\n"):gmatch("(.-)\n%s*\n") do
        if paragraph:find("%S") then
            paragraphs[#paragraphs + 1] = "<p>" .. M.cutout(paragraph) .. "</p>"
        end
    end
    return '<div class="ransomnote-note">' .. table.concat(paragraphs) .. '</div>'
end

return M
