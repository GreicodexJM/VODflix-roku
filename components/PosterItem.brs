sub init()
    m.frame = m.top.findNode("frame")
    m.poster = m.top.findNode("poster")
    m.title = m.top.findNode("title")
end sub

sub contentChanged()
    content = m.top.itemContent
    if content = invalid then return
    m.poster.uri = content.HDPosterUrl
    m.title.text = content.title
end sub

sub focusChanged()
    f = m.top.focusPercent
    if f < 0 then f = 0
    if f > 1 then f = 1
    scale = 1.0 + (0.12 * f)
    m.poster.scale = [scale, scale]
    m.frame.scale = [scale, scale]
    m.frame.opacity = 0.9 * f
    if f > 0.5 then
        m.title.color = "0xFFD36BFF"
    else
        m.title.color = "0xB9C4D4FF"
    end if
end sub

sub rowFocusChanged()
    r = m.top.rowFocusPercent
    if r < 0 then r = 0
    if r > 1 then r = 1
    opacity = 0.55 + (0.45 * r)
    m.poster.opacity = opacity
    m.title.opacity = opacity
end sub
