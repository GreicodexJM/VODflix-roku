sub init()
    m.S = S()
    loadSettings()
    setupNodes()
    setupObservers()
    applyStrings()

    m.view = "browse"
    m.apiQueue = []
    m.apiSeq = 0
    m.requestTag = ""
    m.currentApiTag = ""
    m.browseSeq = 0
    m.browseMode = "home"
    m.browseTotal = 0
    m.browseError = ""
    m.homePending = 0
    m.homeResults = {}
    m.rows = []
    m.catalogQuery = ""
    m.heroItem = invalid
    m.currentDetail = invalid
    m.currentEpisode = invalid
    m.episodes = []
    m.seasons = []
    m.seasonIndex = 0
    m.releaseItems = []
    m.releasesReturnView = "detail"
    m.play = invalid
    m.playDetail = invalid
    m.playEpisode = invalid
    m.playRequestPending = false
    m.phase = "none"
    m.trailerStarted = false
    m.featureStarted = false
    m.resumeLoaded = false
    m.subtitlesLoaded = false
    m.subtitleTracks = []
    m.resumeSeconds = 0.0
    m.countdownDone = false
    m.etaSeconds = 0
    m.lastRemaining = -1
    m.countdownStart = CreateObject("roTimespan")
    m.keyboardMode = ""
    m.navIndex = 0
    m.settingsIndex = 0
    m.detailActions = []
    m.audioResumeOverride = 0.0
    m.pendingAudioStreamIndex = -1
    m.playerMenuActions = []
    m.profiles = []
    m.profileIndex = 0
    m.profileUsername = ""
    m.profileRole = ""
    m.profilePin = ""
    m.pendingProfile = invalid
    m.pendingPin = ""
    m.continueIntent = invalid
    m.preferProvider = ""
    m.preferQuality = ""
    m.preferAudioLanguage = ""
    m.accountName = ""
    m.accountProfiles = []
    m.qrToken = ""
    m.qrNonce = ""
    m.qrPollPending = false

    hideAllViews()
    startAuthFlow()
end sub

' ---------------------------------------------------------------------------
' Configuración y nodos
' ---------------------------------------------------------------------------

sub loadSettings()
    sec = CreateObject("roRegistrySection", "lanvod")
    url = "http://192.168.68.105:8787"
    audio = "latino"
    username = "familia"
    password = ""
    if sec.Exists("serverUrl") then url = sec.Read("serverUrl")
    if sec.Exists("preferredAudio") then audio = sec.Read("preferredAudio")
    if sec.Exists("username") then username = sec.Read("username")
    if sec.Exists("password") then password = sec.Read("password")
    m.accountToken = ""
    if sec.Exists("accountToken") then m.accountToken = sec.Read("accountToken")
    m.serverUrl = normalizeServerUrl(url)
    m.preferredAudio = audio
    m.username = username
    m.password = password
end sub

function normalizeServerUrl(value as String) as String
    url = value.Trim()
    if url = "" then url = "http://192.168.68.105:8787"
    if Left(url, 7) <> "http://" and Left(url, 8) <> "https://" then url = "http://" + url
    while Right(url, 1) = "/"
        url = Left(url, Len(url) - 1)
    end while
    return url
end function

sub persistSetting(key as String, value as String)
    sec = CreateObject("roRegistrySection", "lanvod")
    sec.Write(key, value)
    sec.Flush()
end sub

sub setupNodes()
    m.profileView = m.top.findNode("profileView")
    m.profileList = m.top.findNode("profileList")
    m.profileTitle = m.top.findNode("profileTitle")
    m.profileBrandVod = m.top.findNode("profileBrandVod")
    m.profileBrandFlix = m.top.findNode("profileBrandFlix")
    m.profileStatus = m.top.findNode("profileStatus")
    m.profileHint = m.top.findNode("profileHint")
    m.qrView = m.top.findNode("qrView")
    m.qrImage = m.top.findNode("qrImage")
    m.qrTitle = m.top.findNode("qrTitle")
    m.qrBrandVod = m.top.findNode("qrBrandVod")
    m.qrBrandFlix = m.top.findNode("qrBrandFlix")
    m.qrStatus = m.top.findNode("qrStatus")
    m.qrHint = m.top.findNode("qrHint")
    m.qrTimer = m.top.findNode("qrTimer")
    m.browseView = m.top.findNode("browseView")
    m.detailView = m.top.findNode("detailView")
    m.releasesView = m.top.findNode("releasesView")
    m.settingsView = m.top.findNode("settingsView")
    m.playerView = m.top.findNode("playerView")

    m.brandVod = m.top.findNode("brandVod")
    m.brandFlix = m.top.findNode("brandFlix")
    m.navList = m.top.findNode("navList")

    m.heroBackdrop = m.top.findNode("heroBackdrop")
    m.heroTitle = m.top.findNode("heroTitle")
    m.heroMeta = m.top.findNode("heroMeta")
    m.heroOverview = m.top.findNode("heroOverview")
    m.rowList = m.top.findNode("rowList")
    m.browseStatus = m.top.findNode("browseStatus")

    m.detailBackdrop = m.top.findNode("detailBackdrop")
    m.detailTitle = m.top.findNode("detailTitle")
    m.detailMeta = m.top.findNode("detailMeta")
    m.detailOverview = m.top.findNode("detailOverview")
    m.detailActionList = m.top.findNode("detailActionList")
    m.detailStatus = m.top.findNode("detailStatus")
    m.episodesHeader = m.top.findNode("episodesHeader")
    m.seasonList = m.top.findNode("seasonList")
    m.episodeList = m.top.findNode("episodeList")
    m.detailHint = m.top.findNode("detailHint")

    m.releasesBackdrop = m.top.findNode("releasesBackdrop")
    m.releasesTitle = m.top.findNode("releasesTitle")
    m.releasesEpisode = m.top.findNode("releasesEpisode")
    m.releasesStatus = m.top.findNode("releasesStatus")
    m.releaseList = m.top.findNode("releaseList")
    m.releasesHint = m.top.findNode("releasesHint")
    m.releasesBackList = m.top.findNode("releasesBackList")

    m.settingsTitle = m.top.findNode("settingsTitle")
    m.settingsHelp = m.top.findNode("settingsHelp")
    m.settingsHint = m.top.findNode("settingsHint")
    m.settingsList = m.top.findNode("settingsList")

    m.playBackdrop = m.top.findNode("playBackdrop")
    m.trailerVideo = m.top.findNode("trailerVideo")
    m.featureVideo = m.top.findNode("featureVideo")
    m.playerOverlay = m.top.findNode("playerOverlay")
    m.playerTitle = m.top.findNode("playerTitle")
    m.playerEpisode = m.top.findNode("playerEpisode")
    m.playerCountdown = m.top.findNode("playerCountdown")
    m.playerHint = m.top.findNode("playerHint")
    m.playerMenu = m.top.findNode("playerMenu")
    m.playerMenuTitle = m.top.findNode("playerMenuTitle")
    m.playerMenuList = m.top.findNode("playerMenuList")
    m.playerMenuHint = m.top.findNode("playerMenuHint")

    m.apiPumpTimer = m.top.findNode("apiPumpTimer")
    m.countdownTimer = m.top.findNode("countdownTimer")
    m.saveTimer = m.top.findNode("saveTimer")
    m.heartbeatTimer = m.top.findNode("heartbeatTimer")
    m.apiTask = m.top.findNode("apiTask")
    m.stopTask = m.top.findNode("stopTask")
end sub

sub setupObservers()
    m.navList.observeField("rowItemFocused", "onNavItemFocused")
    m.navList.observeField("rowItemSelected", "onNavSelected")
    m.rowList.observeField("rowItemFocused", "onRowItemFocused")
    m.rowList.observeField("rowItemSelected", "onRowItemSelected")

    m.profileList.observeField("rowItemFocused", "onProfileFocused")
    m.profileList.observeField("rowItemSelected", "onProfileSelected")
    m.detailActionList.observeField("rowItemSelected", "onDetailActionSelected")
    m.seasonList.observeField("rowItemFocused", "onSeasonFocused")
    m.seasonList.observeField("rowItemSelected", "onSeasonSelected")
    m.episodeList.observeField("itemSelected", "onEpisodeSelected")

    m.releasesBackList.observeField("rowItemSelected", "onReleasesBackSelected")
    m.releaseList.observeField("itemSelected", "onReleaseSelected")

    m.settingsList.observeField("itemSelected", "onSettingSelected")
    m.playerMenuList.observeField("itemSelected", "onPlayerMenuItemSelected")

    m.apiTask.observeField("response", "onApiResponse")
    m.apiTask.observeField("state", "onApiTaskState")
    m.apiPumpTimer.observeField("fire", "onApiPumpTimer")
    m.countdownTimer.observeField("fire", "onCountdownTick")
    m.saveTimer.observeField("fire", "onSaveTick")
    m.heartbeatTimer.observeField("fire", "onHeartbeatTick")
    m.qrTimer.observeField("fire", "onQrTimer")
    m.featureVideo.observeField("state", "onFeatureState")
end sub

sub applyStrings()
    buildNavContent()
    buildReleasesBackContent()
    m.releasesHint.text = m.S.releasesHint
    m.detailHint.text = m.S.detailHintMovie
    m.settingsTitle.text = m.S.settingsTitle
    m.settingsHelp.text = m.S.settingsHelp
    m.settingsHint.text = m.S.settingsHint
    m.playerHint.text = m.S.playerHint
    m.playerMenuTitle.text = m.S.playerOptions
    m.playerMenuHint.text = m.S.playerMenuHint
    m.profileBrandVod.text = "Dale"
    m.profileBrandFlix.text = "Play"
    m.profileTitle.text = m.S.profilesTitle
    m.profileHint.text = m.S.profileHint
    m.qrBrandVod.text = "Dale"
    m.qrBrandFlix.text = "Play"
    m.qrTitle.text = m.S.qrTitle
    m.qrHint.text = m.S.qrHint
    m.qrStatus.text = m.S.qrLoading
end sub

sub buildNavContent()
    content = CreateObject("roSGNode", "ContentNode")
    row = content.CreateChild("ContentNode")
    labels = [m.S.home, m.S.movies, m.S.series, m.S.search, m.S.settings]
    for each label in labels
        item = row.CreateChild("ContentNode")
        item.title = label
    end for
    m.navList.content = content
end sub

sub buildReleasesBackContent()
    content = CreateObject("roSGNode", "ContentNode")
    row = content.CreateChild("ContentNode")
    item = row.CreateChild("ContentNode")
    item.title = m.S.back
    m.releasesBackList.content = content
end sub

' ---------------------------------------------------------------------------
' Utilidades de datos
' ---------------------------------------------------------------------------

function jget(obj, key as String, fallback)
    if type(obj) <> "roAssociativeArray" then return fallback
    value = obj[key]
    if value = invalid then return fallback
    return value
end function

function isStringValue(v) as Boolean
    t = type(v)
    return t = "String" or t = "roString"
end function

function asString(v, fallback as String) as String
    if v = invalid then return fallback
    if isStringValue(v) then return v
    return fallback
end function

function asInt(v, fallback as Integer) as Integer
    if v = invalid then return fallback
    t = type(v)
    if t = "Integer" or t = "LongInteger" or t = "roInt" or t = "roLongInteger" or t = "Float" or t = "Double" or t = "roFloat" or t = "roDouble" then
        return Int(v)
    end if
    if isStringValue(v) then return Int(Val(v))
    return fallback
end function

function asFloat(v, fallback as Float) as Float
    if v = invalid then return fallback
    t = type(v)
    if t = "Integer" or t = "LongInteger" or t = "roInt" or t = "roLongInteger" or t = "Float" or t = "Double" or t = "roFloat" or t = "roDouble" then
        return v * 1.0
    end if
    if isStringValue(v) then return Val(v) * 1.0
    return fallback
end function

function asBool(v, fallback as Boolean) as Boolean
    if v = invalid then return fallback
    t = type(v)
    if t = "Boolean" or t = "roBoolean" then return v
    return fallback
end function

function asArray(v)
    if type(v) = "roArray" then return v
    return []
end function

function joinParts(parts, sep as String) as String
    out = ""
    for each part in parts
        partStr = asString(part, "")
        if partStr <> "" then
            if out <> "" then out = out + sep
            out = out + partStr
        end if
    end for
    return out
end function

function absoluteUrl(path)
    p = asString(path, "")
    if p = "" then return ""
    if Left(p, 7) = "http://" or Left(p, 8) = "https://" then return p
    if Left(p, 1) <> "/" then p = "/" + p
    return m.serverUrl + p
end function

function toHex2(n as Integer) as String
    hex = "0123456789ABCDEF"
    v = n Mod 256
    if v < 0 then v = v + 256
    return Mid(hex, Int(v / 16) + 1, 1) + Mid(hex, (v Mod 16) + 1, 1)
end function

function escapeUrl(value as String) as String
    out = ""
    for i = 1 to Len(value)
        ch = Mid(value, i, 1)
        code = Asc(ch)
        if code < 0 then code = code + 65536
        if code >= 48 and code <= 57 then
            out = out + ch
        else if code >= 65 and code <= 90 then
            out = out + ch
        else if code >= 97 and code <= 122 then
            out = out + ch
        else if ch = "-" or ch = "_" or ch = "." or ch = "~" then
            out = out + ch
        else if code < 128 then
            out = out + "%" + toHex2(code)
        else if code < 2048 then
            out = out + "%" + toHex2(192 + Int(code / 64)) + "%" + toHex2(128 + (code Mod 64))
        else
            out = out + "%" + toHex2(224 + Int(code / 4096)) + "%" + toHex2(128 + (Int(code / 64) Mod 64)) + "%" + toHex2(128 + (code Mod 64))
        end if
    end for
    return out
end function

function formatBytes(bytes as Double) as String
    b = bytes * 1.0
    if b <= 0 then return "-"
    if b >= 1073741824.0 then
        whole = Int(b / 1073741824.0)
        frac = Int(((b / 1073741824.0) - whole) * 100.0 + 0.5)
        if frac >= 100 then
            whole = whole + 1
            frac = 0
        end if
        fracStr = frac.ToStr()
        if Len(fracStr) < 2 then fracStr = "0" + fracStr
        return whole.ToStr() + "." + fracStr + " GB"
    end if
    return Int(b / 1048576.0).ToStr() + " MB"
end function

function audioConfidenceText(audio) as String
    if asBool(jget(audio, "verified", false), false) then return m.S.verifiedShort
    conf = asString(jget(audio, "confidence", "baja"), "baja")
    if conf = "alta" then return m.S.filenameShort
    if conf = "media" then return m.S.filenameShort
    return m.S.notConfirmedShort
end function

function etaText(release) as String
    eta = asInt(jget(release, "etaSeconds", 0), 0)
    if eta <= 0 then return "0 s (" + m.S.cachedShort + ")"
    source = asString(jget(release, "etaSource", "estimated"), "estimated")
    label = m.S.estimatedShort
    if source = "measured" then label = m.S.measuredShort
    if source = "realdebrid" then label = "Real-Debrid"
    return eta.ToStr() + " s (" + label + ")"
end function

function audioPreferenceLabel(pref as String) as String
    if pref = "latino" then return m.S.audioLatino
    if pref = "castellano" then return m.S.audioCastellano
    if pref = "espanol" then return m.S.audioSpanish
    return m.S.audioAny
end function

function preferredAudioQuery() as String
    if m.preferredAudio = "latino" then return "es-MX"
    if m.preferredAudio = "castellano" then return "es-ES"
    if m.preferredAudio = "espanol" then return "es-MX,es-ES"
    return ""
end function

function preferredAudioList()
    if m.preferredAudio = "latino" then return ["es-MX"]
    if m.preferredAudio = "castellano" then return ["es-ES"]
    if m.preferredAudio = "espanol" then return ["es-MX", "es-ES"]
    return []
end function

function episodeLabel(episode) as String
    if episode = invalid then return ""
    return "T" + asInt(jget(episode, "seasonNumber", 0), 0).ToStr() + "E" + asInt(jget(episode, "episodeNumber", 0), 0).ToStr() + " · " + asString(jget(episode, "name", ""), "")
end function

function countdownText(remaining as Integer, trailerStarted as Boolean) as String
    if trailerStarted then return m.S.countdownTrailer + " " + remaining.ToStr() + " s"
    if remaining > 25 then return m.S.holdPoster + " · " + remaining.ToStr() + " s"
    return m.S.countdown + " " + remaining.ToStr() + " s"
end function

' ---------------------------------------------------------------------------
' Llamadas al servidor (con cola: una ApiTask, varios trabajos en orden)
' ---------------------------------------------------------------------------

function jsonQuote(value as String) as String
    return Chr(34) + value + Chr(34)
end function

function apiRequest(kind as String, method as String, path as String, query as String, body) as Boolean
    job = {
        kind: kind
        method: method
        url: m.serverUrl + path + query
        body: body
        tag: m.requestTag
    }
    m.requestTag = ""
    m.apiQueue.Push(job)
    pumpApiQueue()
    return true
end function

sub pumpApiQueue()
    if m.apiTask.state = "run" then return
    if m.apiQueue.Count() = 0 then return
    job = m.apiQueue[0]
    m.apiQueue.Delete(0)
    m.currentApiTag = asString(jget(job, "tag", ""), "")
    m.apiSeq = m.apiSeq + 1
    m.apiTask.seq = m.apiSeq
    m.apiTask.kind = asString(jget(job, "kind", ""), "")
    m.apiTask.method = asString(jget(job, "method", "GET"), "GET")
    m.apiTask.url = asString(jget(job, "url", ""), "")
    m.apiTask.username = asString(m.username, "")
    m.apiTask.password = asString(m.password, "")
    m.apiTask.profile = asString(m.profileUsername, "")
    m.apiTask.pin = asString(m.profilePin, "")
    m.apiTask.accountToken = asString(m.accountToken, "")
    body = jget(job, "body", invalid)
    if body = invalid then
        m.apiTask.body = ""
    else if isStringValue(body) then
        m.apiTask.body = body
    else
        m.apiTask.body = FormatJson(body)
    end if
    m.apiTask.control = "RUN"
end sub

sub onApiResponse()
    raw = asString(m.apiTask.response, "")
    handleApiResponse(raw)
    m.apiPumpTimer.control = "start"
end sub

sub onApiTaskState()
    if asString(m.apiTask.state, "") <> "run" then
        m.apiPumpTimer.control = "start"
    end if
end sub

sub onApiPumpTimer()
    pumpApiQueue()
end sub

sub handleApiResponse(raw as String)
    resp = ParseJson(raw)
    if type(resp) <> "roAssociativeArray" then return
    kind = asString(jget(resp, "kind", ""), "")
    if not asBool(jget(resp, "ok", false), false) then
        if kind = "qrStatus" then m.qrPollPending = false
        handleApiError(kind, resp)
        return
    end if
    json = jget(resp, "json", invalid)
    if kind = "profiles" then
        onProfiles(json)
    else if kind = "accountMe" then
        onAccountMe(json)
    else if kind = "qrStart" then
        onQrStart(json)
    else if kind = "qrStatus" then
        m.qrPollPending = false
        onQrStatus(json)
    else if kind = "verifyPin" then
        onVerifyPin(json)
    else if kind = "subtitles" then
        onSubtitles(json)
    else if isRowKind(kind) or Left(kind, 4) = "more" then
        if m.currentApiTag = m.browseSeq.ToStr() then
            onRowData(kind, json)
        end if
    else if kind = "detail" then
        onDetail(json)
    else if kind = "releases" then
        onReleases(json)
    else if kind = "play" then
        onPlay(json)
    else if kind = "resume" then
        onResume(json)
    end if
end sub

function apiErrorMessage(resp) as String
    json = jget(resp, "json", invalid)
    err = jget(json, "error", invalid)
    msg = asString(jget(err, "message", ""), "")
    if msg = "" then msg = m.S.connectionError
    return msg
end function

function isRowKind(kind as String) as Boolean
    return kind = "rowAll" or kind = "rowMovies" or kind = "rowSeries" or kind = "rowSearch" or kind = "rowContinue" or Left(kind, 5) = "plat_"
end function

sub handleApiError(kind as String, resp)
    if kind = "save" or kind = "stop" or kind = "heartbeat" then return
    if kind = "subtitles" then
        m.subtitlesLoaded = true
        tryStartFeature()
        return
    end if
    msg = apiErrorMessage(resp)
    print "VODFLIX_API_ERR kind=" + kind + " msg=" + msg
    if kind = "accountMe" then
        m.accountToken = ""
        persistSetting("accountToken", "")
        m.profileUsername = ""
        showQrLogin()
        return
    else if kind = "qrStart" then
        if m.view = "qr" then
            m.qrStatus.text = m.S.qrError + " " + msg
            m.qrToken = ""
        end if
        return
    else if kind = "qrStatus" then
        if m.view = "qr" then
            m.qrStatus.text = m.S.qrError
        end if
        return
    else if kind = "profiles" then
        m.profileStatus.text = m.S.errorPrefix + msg
        return
    else if kind = "verifyPin" then
        m.profileStatus.text = m.S.profilePinWrong
        if m.pendingProfile <> invalid then
            openKeyboard(m.S.profileAdminPin + " (" + asString(jget(m.pendingProfile, "username", ""), "") + ")", "", "pin")
        end if
        return
    end if
    if Left(kind, 4) = "more" then
        if m.currentApiTag <> m.browseSeq.ToStr() then return
        rest = Mid(kind, 5)
        colon = Instr(1, rest, ":")
        if colon > 1 then
            rowIdx = Int(Val(Left(rest, colon - 1)))
            if rowIdx >= 0 and rowIdx < m.rows.Count() then m.rows[rowIdx].loading = false
        end if
        return
    else if isRowKind(kind) then
        if m.currentApiTag <> m.browseSeq.ToStr() then return
        m.browseError = msg
        m.homePending = m.homePending - 1
        if m.homePending <= 0 then applyRows()
    else if kind = "detail" then
        m.detailTitle.text = m.S.errorPrefix + msg
        m.detailOverview.text = ""
        m.detailActionList.setFocus(true)
    else if kind = "releases" then
        m.releasesStatus.text = m.S.errorPrefix + msg
        m.releaseList.visible = false
        m.releasesBackList.setFocus(true)
    else if kind = "play" then
        m.playRequestPending = false
        setPlayStatus(m.S.errorPrefix + msg)
        if m.view = "releases" then
            if m.releaseItems.Count() > 0 then
                m.releaseList.setFocus(true)
            else
                m.releasesBackList.setFocus(true)
            end if
        else
            m.detailActionList.setFocus(true)
        end if
    else if kind = "resume" then
        m.resumeLoaded = true
        m.resumeSeconds = 0.0
        tryStartFeature()
    end if
end sub

' ---------------------------------------------------------------------------
' Catálogo (filas estilo Netflix + hero)
' ---------------------------------------------------------------------------

function collectionDefs()
    return [
        { key: "netflix", name: "Netflix" }
        { key: "disney", name: "Disney+" }
        { key: "max", name: "HBO Max" }
        { key: "prime", name: "Prime Video" }
        { key: "paramount", name: "Paramount+" }
        { key: "appletv", name: "Apple TV+" }
        { key: "anime", name: "Anime" }
        { key: "kdrama", name: "Dramas coreanos" }
        { key: "jdrama", name: "Dramas japoneses" }
        { key: "cdrama", name: "Dramas chinos" }
        { key: "documentales", name: "Documentales" }
        { key: "cine_latino", name: "Cine latino" }
        { key: "top_rated", name: "Mejor valoradas" }
        { key: "kids", name: "Niños" }
        { key: "adult", name: "Adultos (+18)" }
    ]
end function

sub loadBrowse()
    m.browseSeq = m.browseSeq + 1
    seqTag = m.browseSeq.ToStr()
    m.browseError = ""
    m.browseTotal = 0
    m.homePending = 0
    m.homeResults = { all: invalid, movies: invalid, series: invalid, search: invalid }
    m.rows = []
    m.rowList.content = invalid
    m.heroItem = invalid
    clearHero()
    m.browseStatus.text = m.S.loadingCatalog

    if m.catalogQuery <> "" then
        m.homePending = 1
        m.requestTag = seqTag
        apiRequest("rowSearch", "GET", "/api/catalog", "?page=1&q=" + escapeUrl(m.catalogQuery), invalid)
    else if m.browseMode = "movies" then
        m.homePending = 1
        m.requestTag = seqTag
        apiRequest("rowMovies", "GET", "/api/catalog", "?type=movie&page=1", invalid)
    else if m.browseMode = "series" then
        m.homePending = 1
        m.requestTag = seqTag
        apiRequest("rowSeries", "GET", "/api/catalog", "?type=series&page=1", invalid)
    else
        defs = collectionDefs()
        m.homePending = 4 + defs.Count()
        m.requestTag = seqTag
        apiRequest("rowContinue", "GET", "/api/continue", "?limit=20", invalid)
        m.requestTag = seqTag
        apiRequest("rowAll", "GET", "/api/catalog", "?page=1", invalid)
        m.requestTag = seqTag
        apiRequest("rowMovies", "GET", "/api/catalog", "?type=movie&page=1", invalid)
        m.requestTag = seqTag
        apiRequest("rowSeries", "GET", "/api/catalog", "?type=series&page=1", invalid)
        for each def in defs
            m.requestTag = seqTag
            apiRequest("plat_" + def.key, "GET", "/api/catalog", "?collection=" + def.key + "&page=1", invalid)
        end for
    end if
end sub

sub onRowData(kind as String, json)
    if kind = "rowContinue" then
        items = asArray(jget(json, "items", invalid))
        total = items.Count()
        page = 1
        totalPages = 0
    else
        items = asArray(jget(json, "results", invalid))
        total = asInt(jget(json, "totalResults", items.Count()), items.Count())
        page = asInt(jget(json, "page", 1), 1)
        totalPages = asInt(jget(json, "totalPages", 0), 0)
    end if

    if Left(kind, 4) = "more" then
        rest = Mid(kind, 5)
        colon = Instr(1, rest, ":")
        if colon <= 1 then return
        rowIdx = Int(Val(Left(rest, colon - 1)))
        if rowIdx < 0 or rowIdx >= m.rows.Count() then return
        row = m.rows[rowIdx]
        known = {}
        for each existing in row.items
            k = asString(jget(existing, "id", ""), "")
            if k <> "" then known[k] = true
        end for
        for each it in items
            k = asString(jget(it, "id", ""), "")
            if k <> "" and not known.DoesExist(k) then
                row.items.Push(it)
                known[k] = true
            end if
        end for
        m.rows[rowIdx].page = page
        m.rows[rowIdx].totalPages = totalPages
        m.rows[rowIdx].loading = false
        keepRow = rowIdx
        keepCol = 0
        focusPos = m.rowList.rowItemFocused
        if focusPos <> invalid and focusPos.Count() >= 2 then
            keepRow = asInt(focusPos[0], rowIdx)
            keepCol = asInt(focusPos[1], 0)
        end if
        renderRowList(keepRow, keepCol)
        return
    end if

    m.homeResults[kind] = { items: items, page: page, totalPages: totalPages }
    if kind = "rowAll" or m.browseMode <> "home" or m.catalogQuery <> "" then m.browseTotal = total
    m.homePending = m.homePending - 1
    if m.homePending <= 0 then applyRows()
end sub

function rowSpecForKind(kind as String) as Object
    spec = { type: "", collection: "", query: "" }
    if kind = "rowMovies" then spec.type = "movie"
    if kind = "rowSeries" then spec.type = "series"
    if kind = "rowSearch" then spec.query = m.catalogQuery
    if Left(kind, 5) = "plat_" then spec.collection = Mid(kind, 6)
    return spec
end function

function makeRow(kind as String, title as String, data) as Object
    spec = rowSpecForKind(kind)
    return {
        key: kind
        title: title
        items: data.items
        page: data.page
        totalPages: data.totalPages
        loading: false
        type: spec.type
        collection: spec.collection
        query: spec.query
    }
end function

function catalogQueryFor(row, page as Integer) as String
    q = "?page=" + page.ToStr()
    if row.type <> "" then q = q + "&type=" + row.type
    if row.collection <> "" then q = q + "&collection=" + row.collection
    if row.query <> "" then q = q + "&q=" + escapeUrl(row.query)
    return q
end function

sub applyRows()
    rows = []
    dataSearch = m.homeResults["rowSearch"]
    if dataSearch <> invalid then
        rows.Push(makeRow("rowSearch", m.S.resultsRow, dataSearch))
    else
        if m.browseMode = "home" and m.catalogQuery = "" then
            dataContinue = m.homeResults["rowContinue"]
            if dataContinue <> invalid and dataContinue.items.Count() > 0 then
                rows.Push(makeRow("rowContinue", m.S.continueWatching, dataContinue))
            end if
        end if
        for each pair in [["rowAll", "Populares"], ["rowMovies", m.S.movies], ["rowSeries", m.S.series]]
            data = m.homeResults[pair[0]]
            if data <> invalid and data.items.Count() > 0 then
                rows.Push(makeRow(pair[0], pair[1], data))
            end if
        end for
        if m.browseMode = "home" and m.catalogQuery = "" then
            for each def in collectionDefs()
                key = "plat_" + def.key
                data = m.homeResults[key]
                if data <> invalid and data.items.Count() > 0 then
                    rows.Push(makeRow(key, def.name, data))
                end if
            end for
        end if
    end if

    if rows.Count() = 0 then
        m.rows = []
        m.rowList.content = invalid
        clearHero()
        if m.browseError <> "" then
            m.browseStatus.text = m.S.errorPrefix + m.browseError
        else
            m.browseStatus.text = m.S.emptyCatalog
        end if
        if m.view = "browse" then m.navList.setFocus(true)
        return
    end if

    m.rows = rows
    renderRowList(0, 0)

    if m.catalogQuery <> "" then
        m.browseStatus.text = m.S.resultsWord + " " + m.browseTotal.ToStr() + "  ·  «" + m.catalogQuery + "»  ·  " + m.S.browseHint
    else
        m.browseStatus.text = m.browseTotal.ToStr() + " " + m.S.titlesWord + "  ·  " + m.S.browseHint
    end if
end sub

sub renderRowList(keepRow as Integer, keepCol as Integer)
    content = CreateObject("roSGNode", "ContentNode")
    for i = 0 to m.rows.Count() - 1
        rowNode = content.CreateChild("ContentNode")
        rowNode.title = m.rows[i].title
        for each item in m.rows[i].items
            node = rowNode.CreateChild("ContentNode")
            node.title = asString(jget(item, "title", ""), "")
            poster = absoluteUrl(jget(item, "posterUrl", ""))
            if poster <> "" then
                node.HDPosterUrl = poster
                node.SDPosterUrl = poster
            end if
        end for
    end for
    if keepRow < 0 then keepRow = 0
    if keepRow >= m.rows.Count() then keepRow = m.rows.Count() - 1
    m.rowList.content = content
    m.rowList.jumpToRowItem = [keepRow, keepCol]
    if m.view = "browse" then m.rowList.setFocus(true)
    updateHero(keepRow, keepCol)
end sub

sub requestMoreRow(rowIdx as Integer)
    if rowIdx < 0 or rowIdx >= m.rows.Count() then return
    row = m.rows[rowIdx]
    if row.loading or row.page >= row.totalPages then return
    nextPage = row.page + 1
    m.rows[rowIdx].loading = true
    m.requestTag = m.browseSeq.ToStr()
    apiRequest("more" + rowIdx.ToStr() + ":" + nextPage.ToStr(), "GET", "/api/catalog", catalogQueryFor(row, nextPage), invalid)
end sub

sub onRowItemFocused()
    focusPos = m.rowList.rowItemFocused
    if focusPos = invalid or focusPos.Count() < 2 then return
    rowIdx = asInt(focusPos[0], 0)
    colIdx = asInt(focusPos[1], 0)
    updateHero(rowIdx, colIdx)
    if rowIdx >= 0 and rowIdx < m.rows.Count() then
        row = m.rows[rowIdx]
        if not row.loading and row.page < row.totalPages and colIdx >= row.items.Count() - 4 then
            requestMoreRow(rowIdx)
        end if
    end if
end sub

sub onRowItemSelected()
    selPos = m.rowList.rowItemSelected
    if selPos = invalid or selPos.Count() < 2 then return
    row = asInt(selPos[0], 0)
    col = asInt(selPos[1], 0)
    if row < 0 or row >= m.rows.Count() then return
    items = m.rows[row].items
    if col < 0 or col >= items.Count() then return
    item = items[col]
    if m.rows[row].key = "rowContinue" then
        startContinue(item)
        return
    end if
    openDetail(asString(jget(item, "id", ""), ""), item)
end sub

sub startContinue(item)
    if item = invalid then return
    titleId = asString(jget(item, "id", ""), "")
    if titleId = "" then return
    m.continueIntent = item
    m.currentItemId = titleId
    m.currentDetail = invalid
    m.currentEpisode = invalid
    m.playRequestPending = false
    m.requestTag = ""
    apiRequest("detail", "GET", "/api/title/" + escapeUrl(titleId), "", invalid)
end sub

sub clearHero()
    m.heroBackdrop.uri = ""
    m.heroTitle.text = ""
    m.heroMeta.text = ""
    m.heroOverview.text = ""
end sub

sub updateHero(rowIdx as Integer, colIdx as Integer)
    if rowIdx < 0 or rowIdx >= m.rows.Count() then
        clearHero()
        return
    end if
    items = m.rows[rowIdx].items
    if colIdx < 0 or colIdx >= items.Count() then
        clearHero()
        return
    end if
    item = items[colIdx]
    m.heroItem = item
    backdrop = asString(jget(item, "backdropUrl", ""), "")
    if backdrop = "" then backdrop = asString(jget(item, "posterUrl", ""), "")
    m.heroBackdrop.uri = absoluteUrl(backdrop)
    m.heroTitle.text = asString(jget(item, "title", ""), "")
    metaParts = []
    year = asInt(jget(item, "year", 0), 0)
    if year > 0 then metaParts.Push(year.ToStr())
    if asString(jget(item, "type", "movie"), "movie") = "series" then
        metaParts.Push(m.S.seriesLabel)
    else
        metaParts.Push(m.S.movieLabel)
    end if
    runtime = asInt(jget(item, "runtime", 0), 0)
    if runtime > 0 then metaParts.Push(runtime.ToStr() + " min")
    vote = asFloat(jget(item, "voteAverage", 0), 0.0)
    if vote > 0 then metaParts.Push("★ " + vote.ToStr())
    m.heroMeta.text = joinParts(metaParts, "  ·  ")
    overview = asString(jget(item, "overview", ""), "")
    if overview = "" then overview = m.S.sinopsis
    m.heroOverview.text = overview
end sub

sub onNavItemFocused()
    fp = m.navList.rowItemFocused
    if fp <> invalid and fp.Count() >= 2 then m.navIndex = asInt(fp[1], 0)
end sub

sub onNavSelected()
    sp = m.navList.rowItemSelected
    if sp = invalid or sp.Count() < 2 then return
    idx = asInt(sp[1], 0)
    m.navIndex = idx
    if idx = 0 then
        m.catalogQuery = ""
        m.browseMode = "home"
        loadBrowse()
    else if idx = 1 then
        m.catalogQuery = ""
        m.browseMode = "movies"
        loadBrowse()
    else if idx = 2 then
        m.catalogQuery = ""
        m.browseMode = "series"
        loadBrowse()
    else if idx = 3 then
        openKeyboard(m.S.searchTitle, m.catalogQuery, "search")
    else if idx = 4 then
        showSettings()
    end if
end sub

' ---------------------------------------------------------------------------
' Diálogo de teclado
' ---------------------------------------------------------------------------

sub openKeyboard(title as String, initial as String, mode as String)
    dlg = CreateObject("roSGNode", "KeyboardDialog")
    dlg.title = title
    dlg.buttons = [m.S.accept, m.S.cancel]
    dlg.text = initial
    m.keyboardMode = mode
    dlg.observeField("buttonSelected", "onKeyboardButtonSelected")
    m.top.dialog = dlg
end sub

sub onKeyboardButtonSelected()
    dlg = m.top.dialog
    if dlg = invalid then return
    buttonIndex = asInt(dlg.buttonSelected, 1)
    text = asString(dlg.text, "")
    m.top.dialog = invalid
    if buttonIndex <> 0 then return
    if m.keyboardMode = "search" then
        m.catalogQuery = text.Trim()
        showBrowse()
        loadBrowse()
    else if m.keyboardMode = "server" then
        saveServerUrl(text)
        showSettings()
    else if m.keyboardMode = "username" then
        m.username = text.Trim()
        persistSetting("username", m.username)
        showSettings()
    else if m.keyboardMode = "password" then
        m.password = text
        persistSetting("password", m.password)
        showSettings()
    else if m.keyboardMode = "pin" then
        if m.pendingProfile = invalid then return
        pin = text.Trim()
        if pin = "" then return
        m.pendingPin = pin
        username = asString(jget(m.pendingProfile, "username", ""), "")
        bodyJson = "{" + jsonQuote("username") + ":" + jsonQuote(username) + "," + jsonQuote("pin") + ":" + jsonQuote(pin) + "}"
        apiRequest("verifyPin", "POST", "/api/auth/verify-pin", "", bodyJson)
    end if
end sub

sub saveServerUrl(text as String)
    m.serverUrl = normalizeServerUrl(text)
    persistSetting("serverUrl", m.serverUrl)
    m.catalogQuery = ""
    m.browseMode = "home"
    if m.view = "browse" then loadBrowse()
end sub

' ---------------------------------------------------------------------------
' Vistas
' ---------------------------------------------------------------------------

sub hideAllViews()
    if m.qrTimer <> invalid then m.qrTimer.control = "stop"
    if m.playerMenu <> invalid then m.playerMenu.visible = false
    m.profileView.visible = false
    m.qrView.visible = false
    m.browseView.visible = false
    m.detailView.visible = false
    m.releasesView.visible = false
    m.settingsView.visible = false
    m.playerView.visible = false
end sub

sub showBrowse()
    hideAllViews()
    m.view = "browse"
    m.browseView.visible = true
    if m.rows.Count() > 0 then
        m.rowList.setFocus(true)
        onRowItemFocused()
    else
        m.navList.setFocus(true)
    end if
end sub

' ---------------------------------------------------------------------------
' Selección de perfil
' ---------------------------------------------------------------------------

function profileRoleLabel(profile) as String
    role = asString(jget(profile, "role", "member"), "member")
    if role = "admin" then return m.S.profileAdminLabel
    rating = asString(jget(profile, "maxRating", "x"), "x")
    if rating = "kids" then return m.S.profileKidsLabel
    if rating = "pg13" then return m.S.profilePg13Label
    if rating = "r" then return m.S.profileRLabel
    return m.S.profileXLabel
end function

sub startAuthFlow()
    if asString(m.accountToken, "") <> "" then
        m.requestTag = ""
        apiRequest("accountMe", "GET", "/api/account/me", "", invalid)
    else
        showQrLogin()
    end if
end sub

sub showQrLogin()
    hideAllViews()
    m.view = "qr"
    m.qrView.visible = true
    m.qrTitle.text = m.S.qrTitle
    m.qrHint.text = m.S.qrHint
    m.qrStatus.text = m.S.qrLoading
    m.qrImage.uri = ""
    m.qrToken = ""
    m.qrNonce = ""
    m.qrPollPending = false
    m.profileUsername = ""
    m.qrTimer.control = "stop"
    m.requestTag = ""
    bodyJson = "{" + jsonQuote("platform") + ":" + jsonQuote("roku") + "," + jsonQuote("deviceName") + ":" + jsonQuote("Roku") + "}"
    apiRequest("qrStart", "POST", "/api/auth/qr/start", "", bodyJson)
end sub

sub onQrStart(json)
    if m.view <> "qr" then return
    m.qrToken = asString(jget(json, "token", ""), "")
    m.qrNonce = asString(jget(json, "nonce", ""), "")
    imageUrl = asString(jget(json, "imageUrl", ""), "")
    if m.qrToken = "" or imageUrl = "" then
        m.qrStatus.text = m.S.qrError
        m.qrTimer.control = "start"
        return
    end if
    m.qrImage.uri = absoluteUrl(imageUrl)
    m.qrStatus.text = m.S.qrWait
    m.qrTimer.control = "start"
end sub

sub onQrTimer()
    if m.view <> "qr" then return
    if m.qrToken = "" then
        showQrLogin()
        return
    end if
    if m.qrPollPending then return
    m.qrPollPending = true
    query = "?token=" + escapeUrl(m.qrToken) + "&nonce=" + escapeUrl(m.qrNonce)
    m.requestTag = ""
    apiRequest("qrStatus", "GET", "/api/auth/qr/status", query, invalid)
end sub

sub onQrStatus(json)
    if m.view <> "qr" then return
    status = asString(jget(json, "status", ""), "")
    if status = "pending" then
        return
    else if status = "approved" or status = "claimed" then
        token = asString(jget(json, "sessionToken", ""), "")
        if token = "" then
            if status = "claimed" then
                showQrLogin()
            end if
            return
        end if
        m.qrTimer.control = "stop"
        m.accountToken = token
        persistSetting("accountToken", token)
        account = jget(json, "account", invalid)
        m.accountName = asString(jget(account, "name", ""), "")
        m.accountProfiles = asArray(jget(json, "profiles", invalid))
        m.profileUsername = ""
        showAccountProfiles()
    else if status = "expired" then
        m.qrStatus.text = m.S.qrExpired
        m.qrToken = ""
        showQrLogin()
    end if
end sub

sub onAccountMe(json)
    account = jget(json, "account", invalid)
    m.accountName = asString(jget(account, "name", ""), "")
    m.accountProfiles = asArray(jget(json, "profiles", invalid))
    if m.accountName = "" and m.accountProfiles.Count() = 0 then
        m.accountToken = ""
        persistSetting("accountToken", "")
        m.profileUsername = ""
        showQrLogin()
        return
    end if
    showAccountProfiles()
end sub

sub showAccountProfiles()
    hideAllViews()
    m.view = "profiles"
    m.profileView.visible = true
    m.profileStatus.text = ""
    m.profileTitle.text = m.S.profilesTitle
    if m.accountName <> "" then
        m.profileHint.text = m.S.qrAccountLabel + m.accountName
    else
        m.profileHint.text = m.S.profileHint
    end if
    renderProfileList(m.accountProfiles)
end sub

sub renderProfileList(profiles)
    m.profiles = profiles
    if profiles.Count() = 0 then
        m.profileList.content = invalid
        m.profileStatus.text = m.S.emptyCatalog
        return
    end if
    content = CreateObject("roSGNode", "ContentNode")
    row = content.CreateChild("ContentNode")
    for i = 0 to profiles.Count() - 1
        p = profiles[i]
        node = row.CreateChild("ContentNode")
        node.title = asString(jget(p, "username", ""), "")
        node.description = profileRoleLabel(p)
    end for
    m.profileList.content = content
    m.profileList.jumpToRowItem = [0, 0]
    m.profileList.setFocus(true)
end sub

sub showProfiles()
    hideAllViews()
    m.view = "profiles"
    m.profileView.visible = true
    m.profileStatus.text = m.S.profileLoading
    m.profileList.content = invalid
    m.pendingProfile = invalid
    m.pendingPin = ""
    if asString(m.accountToken, "") <> "" then
        m.requestTag = ""
        apiRequest("accountMe", "GET", "/api/account/me", "", invalid)
    else
        showQrLogin()
    end if
end sub

sub onProfiles(json)
    renderProfileList(asArray(jget(json, "profiles", invalid)))
end sub

sub onProfileFocused()
    fp = m.profileList.rowItemFocused
    if fp <> invalid and fp.Count() >= 2 then m.profileIndex = asInt(fp[1], 0)
end sub

sub onProfileSelected()
    sp = m.profileList.rowItemSelected
    if sp = invalid or sp.Count() < 2 then return
    idx = asInt(sp[1], 0)
    if idx < 0 or idx >= m.profiles.Count() then return
    profile = m.profiles[idx]
    if asString(jget(profile, "role", "member"), "member") = "admin" then
        m.pendingProfile = profile
        m.pendingPin = ""
        m.profileStatus.text = m.S.profilePinPrompt
        openKeyboard(m.S.profileAdminPin + " (" + asString(jget(profile, "username", ""), "") + ")", "", "pin")
    else
        selectProfile(profile, "")
    end if
end sub

sub onVerifyPin(json)
    if m.pendingProfile = invalid then return
    profile = m.pendingProfile
    pin = m.pendingPin
    selectProfile(profile, pin)
end sub

sub selectProfile(profile, pin as String)
    m.profileUsername = asString(jget(profile, "username", ""), "")
    m.profileRole = asString(jget(profile, "role", "member"), "member")
    m.profilePin = pin
    m.pendingProfile = invalid
    m.pendingPin = ""
    m.profileStatus.text = ""
    m.currentDetail = invalid
    m.currentEpisode = invalid
    m.play = invalid
    m.continueIntent = invalid
    m.rows = []
    m.catalogQuery = ""
    m.browseMode = "home"
    m.browseMode = "home"
    m.requestTag = ""
    showBrowse()
    loadBrowse()
end sub

sub setDetailActions(defs)
    m.detailActions = []
    content = CreateObject("roSGNode", "ContentNode")
    row = content.CreateChild("ContentNode")
    for each def in defs
        m.detailActions.Push(def[0])
        item = row.CreateChild("ContentNode")
        item.title = def[1]
    end for
    m.detailActionList.content = content
end sub

sub onDetailActionSelected()
    sp = m.detailActionList.rowItemSelected
    if sp = invalid or sp.Count() < 2 then return
    idx = asInt(sp[1], 0)
    if idx < 0 or idx >= m.detailActions.Count() then return
    action = m.detailActions[idx]
    if action = "play" then
        requestPlay("")
    else if action = "sources" then
        if m.currentDetail <> invalid then openReleases(m.currentDetail, m.currentEpisode)
    else if action = "back" then
        onDetailBack()
    end if
end sub

sub openDetail(titleId as String, summaryItem)
    if titleId = "" then return
    m.continueIntent = invalid
    m.currentItemId = titleId
    m.currentDetail = invalid
    m.currentEpisode = invalid
    m.episodes = []
    hideAllViews()
    m.view = "detail"
    m.detailView.visible = true
    m.episodesHeader.visible = false
    m.seasonList.visible = false
    m.seasonList.content = invalid
    m.episodeList.visible = false
    m.episodeList.content = invalid
    m.detailStatus.text = m.S.loadingTitle
    m.detailHint.text = ""
    if summaryItem <> invalid then
        populateDetailSummary(summaryItem)
    else
        m.detailBackdrop.uri = ""
        m.detailTitle.text = ""
        m.detailMeta.text = ""
        m.detailOverview.text = ""
    end if
    setDetailActions([["back", m.S.back]])
    m.detailActionList.jumpToRowItem = [0, 0]
    m.detailActionList.setFocus(true)
    apiRequest("detail", "GET", "/api/title/" + escapeUrl(titleId), "", invalid)
end sub

sub populateDetailSummary(item)
    backdrop = asString(jget(item, "backdropUrl", ""), "")
    if backdrop = "" then backdrop = asString(jget(item, "posterUrl", ""), "")
    m.detailBackdrop.uri = absoluteUrl(backdrop)
    m.detailTitle.text = asString(jget(item, "title", ""), "")
    metaParts = []
    year = asInt(jget(item, "year", 0), 0)
    if year > 0 then metaParts.Push(year.ToStr())
    if asString(jget(item, "type", "movie"), "movie") = "series" then
        metaParts.Push(m.S.seriesLabel)
    else
        metaParts.Push(m.S.movieLabel)
    end if
    m.detailMeta.text = joinParts(metaParts, "  ·  ")
    m.detailOverview.text = asString(jget(item, "overview", ""), "")
end sub

sub onDetail(json)
    if type(json) <> "roAssociativeArray" then
        m.continueIntent = invalid
        m.detailTitle.text = m.S.connectionError
        return
    end if
    if m.continueIntent <> invalid then
        item = m.continueIntent
        m.continueIntent = invalid
        m.currentDetail = json
        m.currentEpisode = invalid
        ep = jget(item, "episode", invalid)
        if ep <> invalid then
            targetId = asString(jget(ep, "id", ""), "")
            seasons = asArray(jget(json, "seasons", invalid))
            for each season in seasons
                for each candidate in asArray(jget(season, "episodes", invalid))
                    if asString(jget(candidate, "id", ""), "") = targetId then m.currentEpisode = candidate
                end for
            end for
        end if
        requestPlay("")
        return
    end if
    showDetail(json)
end sub

sub showDetail(detail)
    if detail = invalid then
        showBrowse()
        return
    end if
    prevId = ""
    if m.currentDetail <> invalid then prevId = asString(jget(m.currentDetail, "id", ""), "")
    newId = asString(jget(detail, "id", ""), "")
    if prevId <> newId then m.seasonIndex = 0
    m.currentDetail = detail
    m.currentEpisode = invalid
    hideAllViews()
    m.view = "detail"
    m.detailView.visible = true
    populateDetail(detail)
end sub

sub populateDetail(detail)
    m.currentDetail = detail
    m.currentEpisode = invalid
    backdrop = asString(jget(detail, "backdropUrl", ""), "")
    if backdrop = "" then backdrop = asString(jget(detail, "posterUrl", ""), "")
    m.detailBackdrop.uri = absoluteUrl(backdrop)
    m.detailTitle.text = asString(jget(detail, "title", ""), "")

    metaParts = []
    year = asInt(jget(detail, "year", 0), 0)
    if year > 0 then metaParts.Push(year.ToStr())
    runtime = asInt(jget(detail, "runtime", 0), 0)
    if runtime > 0 then metaParts.Push(runtime.ToStr() + " min")
    vote = asFloat(jget(detail, "voteAverage", 0), 0.0)
    if vote > 0 then metaParts.Push("★ " + vote.ToStr())
    isSeries = (asString(jget(detail, "type", "movie"), "movie") = "series")
    if isSeries then
        metaParts.Push(asInt(jget(detail, "seasonCount", 0), 0).ToStr() + " " + m.S.season + "s · " + asInt(jget(detail, "episodeCount", 0), 0).ToStr() + " " + m.S.episode + "s")
    end if
    m.detailMeta.text = joinParts(metaParts, "  ·  ")

    genres = asArray(jget(detail, "genres", invalid))
    genreParts = []
    for each g in genres
        name = asString(jget(g, "name", ""), "")
        if name <> "" then genreParts.Push(name)
    end for
    genreText = joinParts(genreParts, " / ")
    overview = asString(jget(detail, "overview", ""), "")
    if overview = "" then overview = m.S.sinopsis
    if genreText <> "" then overview = genreText + "  ·  " + overview
    m.detailOverview.text = overview

    m.detailStatus.text = ""

    if isSeries then
        m.seasons = asArray(jget(detail, "seasons", invalid))
        if m.seasonIndex < 0 or m.seasonIndex >= m.seasons.Count() then m.seasonIndex = 0
        m.episodesHeader.visible = true
        m.seasonList.visible = true
        m.episodeList.visible = true
        buildSeasonList(detail)
        buildEpisodeList(detail)
        m.detailHint.text = m.S.chooseEpisode
        setDetailActions([["back", m.S.back]])
        m.detailActionList.jumpToRowItem = [0, 0]
        if m.episodes.Count() > 0 then
            m.episodeList.setFocus(true)
        else if m.seasons.Count() > 0 then
            m.seasonList.setFocus(true)
        else
            m.detailActionList.setFocus(true)
        end if
    else
        m.seasons = []
        m.episodesHeader.visible = false
        m.seasonList.visible = false
        m.seasonList.content = invalid
        m.episodeList.visible = false
        m.episodeList.content = invalid
        m.detailHint.text = m.S.detailHintMovie
        setDetailActions([["play", m.S.play], ["sources", m.S.sources], ["back", m.S.back]])
        m.detailActionList.jumpToRowItem = [0, 0]
        m.detailActionList.setFocus(true)
    end if
end sub

function seasonLabel(season, index as Integer) as String
    name = asString(jget(season, "name", ""), "")
    if name = "" then
        num = asInt(jget(season, "seasonNumber", index + 1), index + 1)
        name = m.S.season + " " + num.ToStr()
    end if
    return name
end function

sub buildSeasonList(detail)
    if m.seasons.Count() = 0 then
        m.seasonList.content = invalid
        return
    end if
    content = CreateObject("roSGNode", "ContentNode")
    row = content.CreateChild("ContentNode")
    for i = 0 to m.seasons.Count() - 1
        season = m.seasons[i]
        node = row.CreateChild("ContentNode")
        node.title = seasonLabel(season, i)
        node.addFields({ selected: i = m.seasonIndex })
    end for
    m.seasonList.content = content
    m.seasonList.jumpToRowItem = [0, m.seasonIndex]
end sub

sub buildEpisodeList(detail)
    m.episodes = []
    content = CreateObject("roSGNode", "ContentNode")
    if m.seasonIndex >= 0 and m.seasonIndex < m.seasons.Count() then
        episodes = asArray(jget(m.seasons[m.seasonIndex], "episodes", invalid))
        for each ep in episodes
            m.episodes.Push(ep)
            node = content.CreateChild("ContentNode")
            node.title = episodeLabel(ep)
            ov = asString(jget(ep, "overview", ""), "")
            if Len(ov) > 130 then ov = Left(ov, 127) + "..."
            if ov = "" then ov = m.S.sinopsis
            node.description = ov
        end for
    end if
    m.episodeList.content = content
    m.episodeList.jumpToItem = 0
    seasonTitle = ""
    if m.seasonIndex >= 0 and m.seasonIndex < m.seasons.Count() then
        seasonTitle = seasonLabel(m.seasons[m.seasonIndex], m.seasonIndex)
    end if
    if seasonTitle <> "" then
        m.episodesHeader.text = m.S.episodes + "  ·  " + seasonTitle + "  ·  " + m.episodes.Count().ToStr()
    else
        m.episodesHeader.text = m.S.episodes
    end if
end sub

sub onSeasonFocused()
    sp = m.seasonList.rowItemFocused
    if sp = invalid or sp.Count() < 2 then return
    idx = asInt(sp[1], 0)
    if idx < 0 or idx >= m.seasons.Count() then return
    if idx = m.seasonIndex then return
    m.seasonIndex = idx
    buildSeasonList(m.currentDetail)
    buildEpisodeList(m.currentDetail)
end sub

sub onSeasonSelected()
    sp = m.seasonList.rowItemSelected
    if sp = invalid or sp.Count() < 2 then return
    idx = asInt(sp[1], 0)
    if idx >= 0 and idx < m.seasons.Count() then
        if idx <> m.seasonIndex then
            m.seasonIndex = idx
            buildSeasonList(m.currentDetail)
            buildEpisodeList(m.currentDetail)
        end if
        if m.episodes.Count() > 0 then m.episodeList.setFocus(true)
    end if
end sub

sub onEpisodeSelected()
    idx = m.episodeList.itemSelected
    if idx < 0 or idx >= m.episodes.Count() then return
    if m.currentDetail = invalid then return
    showEpisodeView(m.currentDetail, m.episodes[idx])
end sub

sub showEpisodeView(detail, episode)
    if detail = invalid or episode = invalid then return
    hideAllViews()
    m.view = "episode"
    m.detailView.visible = true
    m.currentDetail = detail
    m.currentEpisode = episode

    backdrop = asString(jget(detail, "backdropUrl", ""), "")
    if backdrop = "" then backdrop = asString(jget(detail, "posterUrl", ""), "")
    m.detailBackdrop.uri = absoluteUrl(backdrop)
    m.detailTitle.text = episodeLabel(episode)

    metaParts = []
    seriesTitle = asString(jget(detail, "title", ""), "")
    if seriesTitle <> "" then metaParts.Push(seriesTitle)
    runtime = asInt(jget(episode, "runtime", 0), 0)
    if runtime > 0 then metaParts.Push(runtime.ToStr() + " min")
    airDate = asString(jget(episode, "airDate", ""), "")
    if airDate <> "" then metaParts.Push(Left(airDate, 4))
    m.detailMeta.text = joinParts(metaParts, "  ·  ")

    overview = asString(jget(episode, "overview", ""), "")
    if overview = "" then overview = m.S.sinopsis
    m.detailOverview.text = overview

    m.detailStatus.text = ""
    m.episodesHeader.visible = false
    m.seasonList.visible = false
    m.seasonList.content = invalid
    m.episodeList.visible = false
    m.episodeList.content = invalid
    m.detailHint.text = m.S.detailHintMovie
    setDetailActions([["play", m.S.play], ["sources", m.S.sources], ["back", m.S.back]])
    m.detailActionList.jumpToRowItem = [0, 0]
    m.detailActionList.setFocus(true)
end sub

sub onDetailBack()
    if m.view = "episode" then
        showDetail(m.currentDetail)
    else if m.view = "detail" then
        showBrowse()
    else if m.view = "releases" then
        returnFromReleases()
    end if
end sub

' ---------------------------------------------------------------------------
' Fuentes
' ---------------------------------------------------------------------------

sub openReleases(detail, episode)
    if detail = invalid then return
    m.releasesReturnView = m.view
    m.currentDetail = detail
    m.currentEpisode = episode
    m.releaseItems = []
    m.playRequestPending = false
    hideAllViews()
    m.view = "releases"
    m.releasesView.visible = true
    backdrop = asString(jget(detail, "backdropUrl", ""), "")
    if backdrop = "" then backdrop = asString(jget(detail, "posterUrl", ""), "")
    m.releasesBackdrop.uri = absoluteUrl(backdrop)
    m.releasesTitle.text = asString(jget(detail, "title", ""), "")
    if episode <> invalid then
        m.releasesEpisode.text = episodeLabel(episode)
    else
        m.releasesEpisode.text = m.S.movieLabel
    end if
    m.releasesStatus.text = m.S.loadingReleases
    m.releaseList.visible = false
    m.releaseList.content = invalid
    m.releasesBackList.setFocus(true)

    titleId = asString(jget(detail, "id", ""), "")
    query = "?"
    if episode <> invalid then query = query + "episodeId=" + escapeUrl(asString(jget(episode, "id", ""), "")) + "&"
    pref = preferredAudioQuery()
    if pref <> "" then query = query + "preferredAudio=" + escapeUrl(pref)
    apiRequest("releases", "GET", "/api/title/" + escapeUrl(titleId) + "/releases", query, invalid)
end sub

sub returnFromReleases()
    if m.releasesReturnView = "episode" and m.currentDetail <> invalid and m.currentEpisode <> invalid then
        showEpisodeView(m.currentDetail, m.currentEpisode)
    else if m.currentDetail <> invalid then
        showDetail(m.currentDetail)
    else
        showBrowse()
    end if
end sub

sub onReleases(json)
    releases = asArray(jget(json, "releases", invalid))
    m.releaseItems = []
    content = CreateObject("roSGNode", "ContentNode")
    for each release in releases
        m.releaseItems.Push(release)
        audio = jget(release, "audio", invalid)
        audioLabel = asString(jget(audio, "label", "Audio sin identificar"), "Audio sin identificar")
        quality = asString(jget(release, "quality", "desconocida"), "desconocida")
        seeders = asInt(jget(release, "seeders", 0), 0)
        line1 = quality + " · " + audioLabel + " · " + audioConfidenceText(audio) + " · " + seeders.ToStr() + " " + m.S.seedsShort
        fname = asString(jget(release, "filename", ""), "")
        if fname = "" then fname = asString(jget(release, "releaseName", ""), "")
        line2 = fname + "  ·  " + formatBytes(asFloat(jget(release, "sizeBytes", 0), 0.0)) + "  ·  " + etaText(release)
        node = content.CreateChild("ContentNode")
        node.title = line1
        node.description = line2
    end for
    m.releaseList.content = content
    m.releaseList.jumpToItem = 0

    if m.releaseItems.Count() = 0 then
        status = jget(json, "indexerStatus", invalid)
        msg = asString(jget(status, "message", ""), "")
        if msg = "" then msg = m.S.noReleases
        m.releasesStatus.text = msg
        m.releaseList.visible = false
        m.releasesBackList.setFocus(true)
    else
        m.releasesStatus.text = m.S.releasesReady
        m.releaseList.visible = true
        m.releaseList.setFocus(true)
    end if
end sub

sub onReleaseSelected()
    if m.playRequestPending then return
    idx = m.releaseList.itemSelected
    if idx < 0 or idx >= m.releaseItems.Count() then return
    release = m.releaseItems[idx]
    requestPlay(asString(jget(release, "id", ""), ""))
end sub

sub setPlayStatus(text as String)
    if m.view = "releases" then
        m.releasesStatus.text = text
    else
        m.detailStatus.text = text
    end if
end sub

sub requestPlay(releaseId as String)
    if m.currentDetail = invalid then return
    titleId = asString(jget(m.currentDetail, "id", ""), "")
    if titleId = "" then return
    m.playRequestPending = true
    setPlayStatus(m.S.loadingPlay)
    bodyJson = "{" + jsonQuote("titleId") + ":" + jsonQuote(titleId)
    bodyJson = bodyJson + "," + jsonQuote("client") + ":" + jsonQuote("roku")
    if releaseId <> "" then bodyJson = bodyJson + "," + jsonQuote("releaseId") + ":" + jsonQuote(releaseId)
    if m.currentEpisode <> invalid then
        epId = asString(jget(m.currentEpisode, "id", ""), "")
        if epId <> "" then bodyJson = bodyJson + "," + jsonQuote("episodeId") + ":" + jsonQuote(epId)
    end if
    pref = preferredAudioList()
    if pref.Count() > 0 then
        arrJson = "["
        for i = 0 to pref.Count() - 1
            if i > 0 then arrJson = arrJson + ","
            arrJson = arrJson + jsonQuote(asString(pref[i], ""))
        end for
        arrJson = arrJson + "]"
        bodyJson = bodyJson + "," + jsonQuote("preferredAudio") + ":" + arrJson
    end if
    if m.pendingAudioStreamIndex >= 0 then
        bodyJson = bodyJson + "," + jsonQuote("audioStreamIndex") + ":" + m.pendingAudioStreamIndex.ToStr()
        m.pendingAudioStreamIndex = -1
    end if
    if m.preferProvider <> "" then
        bodyJson = bodyJson + "," + jsonQuote("preferProvider") + ":" + jsonQuote(m.preferProvider)
        m.preferProvider = ""
    end if
    if m.preferQuality <> "" then
        bodyJson = bodyJson + "," + jsonQuote("preferQuality") + ":" + jsonQuote(m.preferQuality)
        m.preferQuality = ""
    end if
    if m.preferAudioLanguage <> "" then
        bodyJson = bodyJson + "," + jsonQuote("preferAudioLanguage") + ":" + jsonQuote(m.preferAudioLanguage)
        m.preferAudioLanguage = ""
    end if
    bodyJson = bodyJson + "}"
    apiRequest("play", "POST", "/api/play", "", bodyJson)
end sub

sub onReleasesBackSelected()
    returnFromReleases()
end sub

' ---------------------------------------------------------------------------
' Ajustes
' ---------------------------------------------------------------------------

sub showSettings()
    hideAllViews()
    m.view = "settings"
    m.settingsView.visible = true
    m.settingsTitle.text = m.S.settingsTitle
    m.settingsHelp.text = m.S.settingsHelp
    m.settingsHint.text = m.S.settingsHint
    refreshSettingsList()
end sub

sub refreshSettingsList()
    if m.settingsIndex < 0 or m.settingsIndex > 6 then m.settingsIndex = 0
    content = CreateObject("roSGNode", "ContentNode")
    userText = m.S.notSet
    if asString(m.username, "") <> "" then userText = m.username
    passText = m.S.notSet
    if asString(m.password, "") <> "" then passText = "••••••••"
    profileText = asString(m.profileUsername, "")
    if profileText = "" then profileText = m.S.notSet
    labels = [
        "Servidor: " + m.serverUrl
        m.S.usernameLabel + ": " + userText
        m.S.passwordLabel + ": " + passText
        m.S.audioPreferred + ": " + audioPreferenceLabel(m.preferredAudio)
        m.S.changeProfile + " (" + profileText + ")"
        m.S.qrUseOtherAccount
        m.S.back
    ]
    for each label in labels
        node = content.CreateChild("ContentNode")
        node.title = label
    end for
    m.settingsList.content = content
    m.settingsList.jumpToItem = m.settingsIndex
    if m.view = "settings" then m.settingsList.setFocus(true)
end sub

sub onSettingSelected()
    idx = asInt(m.settingsList.itemSelected, 0)
    m.settingsIndex = idx
    if idx = 0 then
        openKeyboard(m.S.serverDialogTitle, m.serverUrl, "server")
    else if idx = 1 then
        openKeyboard(m.S.usernameLabel, asString(m.username, ""), "username")
    else if idx = 2 then
        openKeyboard(m.S.passwordLabel, asString(m.password, ""), "password")
    else if idx = 3 then
        onCycleAudio()
    else if idx = 4 then
        showProfiles()
    else if idx = 5 then
        m.accountToken = ""
        persistSetting("accountToken", "")
        m.profileUsername = ""
        showQrLogin()
    else if idx = 6 then
        showBrowse()
    end if
end sub

sub onCycleAudio()
    if m.preferredAudio = "latino" then
        m.preferredAudio = "castellano"
    else if m.preferredAudio = "castellano" then
        m.preferredAudio = "espanol"
    else if m.preferredAudio = "espanol" then
        m.preferredAudio = "cualquiera"
    else
        m.preferredAudio = "latino"
    end if
    persistSetting("preferredAudio", m.preferredAudio)
    refreshSettingsList()
end sub

' ---------------------------------------------------------------------------
' Reproducción
' ---------------------------------------------------------------------------

sub onPlay(json)
    m.playRequestPending = false
    if type(json) <> "roAssociativeArray" then
        setPlayStatus(m.S.connectionError)
        focusAfterPlayError()
        return
    end if
    hls = asString(jget(json, "hlsUrl", ""), "")
    if hls = "" then
        setPlayStatus(m.S.hlsMissing)
        focusAfterPlayError()
        return
    end if
    m.play = json
    m.playDetail = m.currentDetail
    m.playEpisode = m.currentEpisode
    hideAllViews()
    m.view = "player"
    m.playerView.visible = true
    startPlayback(json)
end sub

sub focusAfterPlayError()
    if m.view = "browse" then
        if m.rows.Count() > 0 then
            m.rowList.setFocus(true)
        else
            m.navList.setFocus(true)
        end if
    else if m.view = "releases" then
        if m.releaseItems.Count() > 0 then
            m.releaseList.setFocus(true)
        else
            m.releasesBackList.setFocus(true)
        end if
    else
        m.detailActionList.setFocus(true)
    end if
end sub

function audioTrackFor(play, selectedIndex as Integer)
    tracks = asArray(jget(play, "audioTracks", invalid))
    for each tr in tracks
        if asInt(jget(tr, "index", -1), -1) = selectedIndex then return tr
    end for
    if tracks.Count() > 0 then return tracks[0]
    return invalid
end function

function nativeAudioTracks() as Object
    if m.featureVideo = invalid then return []
    tracks = m.featureVideo.availableAudioTracks
    if type(tracks) = "roArray" then return tracks
    return []
end function

function currentNativeAudioName() as String
    tracks = nativeAudioTracks()
    if tracks.Count() = 0 then return ""
    cur = asString(m.featureVideo.audioTrack, "")
    if cur = "" then cur = asString(m.featureVideo.currentAudioTrack, "")
    for each tr in tracks
        if asString(jget(tr, "Track", ""), "") = cur then return asString(jget(tr, "Name", ""), "")
    end for
    return ""
end function

sub openPlayerMenu()
    if m.play = invalid then return
    m.playerMenu.visible = true
    m.playerMenuTitle.text = m.S.playerOptions
    m.playerMenuHint.text = m.S.playerMenuHint
    content = CreateObject("roSGNode", "ContentNode")
    m.playerMenuActions = []
    item = content.CreateChild("ContentNode")
    item.title = m.S.playerResume
    m.playerMenuActions.Push("resume")
    tracks = asArray(jget(m.play, "audioTracks", invalid))
    native = nativeAudioTracks()
    if tracks.Count() > 1 or native.Count() > 1 then
        label = m.S.playerAudio
        nativeName = currentNativeAudioName()
        if nativeName <> "" then
            label = label + ": " + nativeName
        else
            tr = audioTrackFor(m.play, asInt(jget(m.play, "audioStreamIndex", -1), -1))
            if tr <> invalid then label = label + ": " + asString(jget(tr, "label", ""), "")
        end if
        item = content.CreateChild("ContentNode")
        item.title = label + "  (cambiar)"
        m.playerMenuActions.Push("audio")
    end if
    item = content.CreateChild("ContentNode")
    item.title = m.S.playerExit
    m.playerMenuActions.Push("exit")
    m.playerMenuList.content = content
    m.playerMenuList.jumpToItem = 0
    m.playerMenuList.setFocus(true)
end sub

sub closePlayerMenu()
    m.playerMenu.visible = false
    if m.featureVideo.visible then m.featureVideo.setFocus(true)
end sub

sub onPlayerMenuItemSelected()
    idx = asInt(m.playerMenuList.itemSelected, 0)
    if idx < 0 or idx >= m.playerMenuActions.Count() then return
    action = m.playerMenuActions[idx]
    if action = "resume" then
        closePlayerMenu()
    else if action = "audio" then
        switchAudioTrack()
    else if action = "exit" then
        m.playerMenu.visible = false
        returnFromPlayback(true)
    end if
end sub

sub switchAudioTrack()
    if m.play = invalid then return
    native = nativeAudioTracks()
    if native.Count() > 1 then
        cur = asString(m.featureVideo.audioTrack, "")
        if cur = "" then cur = asString(m.featureVideo.currentAudioTrack, "")
        curIdx = 0
        for i = 0 to native.Count() - 1
            if asString(jget(native[i], "Track", ""), "") = cur then curIdx = i
        end for
        nextIdx = (curIdx + 1) mod native.Count()
        nextId = asString(jget(native[nextIdx], "Track", ""), "")
        if nextId <> "" then
            m.featureVideo.audioTrack = nextId
            m.playerMenu.visible = false
            if m.featureVideo.visible then m.featureVideo.setFocus(true)
            return
        end if
    end if
    tracks = asArray(jget(m.play, "audioTracks", invalid))
    if tracks.Count() < 2 then return
    cur = asInt(jget(m.play, "audioStreamIndex", -1), -1)
    curIdx = 0
    for i = 0 to tracks.Count() - 1
        if asInt(jget(tracks[i], "index", -2), -2) = cur then curIdx = i
    end for
    nextIdx = (curIdx + 1) mod tracks.Count()
    nextTrack = tracks[nextIdx]
    nextStream = asInt(jget(nextTrack, "index", -1), -1)
    if nextStream < 0 then return
    resumeAt = 0.0
    if m.featureStarted then
        fetched = asFloat(m.featureVideo.position, 0.0)
        if fetched > 1.0 then resumeAt = fetched
    end if
    detail = m.playDetail
    ep = m.playEpisode
    releaseId = asString(jget(m.play, "releaseId", ""), "")
    m.playerMenu.visible = false
    cleanupPlayback(false)
    m.currentDetail = detail
    m.currentEpisode = ep
    m.audioResumeOverride = resumeAt
    m.pendingAudioStreamIndex = nextStream
    requestPlay(releaseId)
end sub

sub startPlayback(play)
    m.trailerStarted = false
    m.featureStarted = false
    m.resumeLoaded = false
    m.subtitlesLoaded = false
    m.subtitleTracks = []
    m.resumeSeconds = 0.0
    m.countdownDone = false
    m.etaSeconds = asInt(jget(play, "etaSeconds", 0), 0)
    m.lastRemaining = -1
    m.phase = "countdown"

    m.playerTitle.text = asString(jget(m.playDetail, "title", ""), "")
    if m.playEpisode <> invalid then
        m.playerEpisode.text = episodeLabel(m.playEpisode)
    else
        m.playerEpisode.text = m.S.movieLabel
    end if
    tr = audioTrackFor(play, asInt(jget(play, "audioStreamIndex", -1), -1))
    if tr <> invalid then
        trLabel = asString(jget(tr, "label", ""), "")
        if trLabel <> "" then m.playerEpisode.text = m.playerEpisode.text + " · " + m.S.playerAudio + ": " + trLabel
    end if
    m.playerHint.text = m.S.playerHint

    backdrop = asString(jget(m.playDetail, "backdropUrl", ""), "")
    if backdrop = "" then backdrop = asString(jget(m.playDetail, "posterUrl", ""), "")
    m.playBackdrop.uri = absoluteUrl(backdrop)
    m.playBackdrop.visible = true
    m.trailerVideo.visible = false
    m.featureVideo.visible = false
    m.playerOverlay.visible = true

    m.countdownStart.Mark()
    m.saveTimer.control = "stop"
    m.countdownTimer.control = "stop"
    if m.heartbeatTimer <> invalid then m.heartbeatTimer.control = "start"

    if m.etaSeconds <= 0 then
        m.countdownDone = true
        m.phase = "waiting"
        m.playerCountdown.text = m.S.countdownStarting
    else
        m.playerCountdown.text = countdownText(m.etaSeconds, false)
        m.countdownTimer.control = "start"
    end if

    titleId = asString(jget(play, "titleId", ""), "")
    episodeId = asString(jget(play, "episodeId", ""), "")
    query = "?titleId=" + escapeUrl(titleId)
    if episodeId <> "" then query = query + "&episodeId=" + escapeUrl(episodeId)
    apiRequest("resume", "GET", "/api/resume", query, invalid)
    subQuery = ""
    if episodeId <> "" then subQuery = "?episodeId=" + escapeUrl(episodeId)
    apiRequest("subtitles", "GET", "/api/subtitles/" + escapeUrl(titleId), subQuery, invalid)
end sub

sub onSubtitles(json)
    tracks = asArray(jget(json, "tracks", invalid))
    m.subtitleTracks = []
    for each tr in tracks
        url = asString(jget(tr, "srtUrl", ""), "")
        if url = "" then
            vttUrl = asString(jget(tr, "url", ""), "")
            if vttUrl <> "" then url = Replace(vttUrl, ".vtt", ".srt")
        end if
        if url <> "" then
            lang = asString(jget(tr, "language", "es"), "es")
            if Left(lang, 2) = "es" then lang = "spa"
            desc = asString(jget(tr, "label", ""), "Español")
            if desc = "" then desc = "Español"
            m.subtitleTracks.Push({ Language: lang, Description: desc, TrackName: absoluteUrl(url) })
        end if
    end for
    m.subtitlesLoaded = true
    tryStartFeature()
end sub

sub onResume(json)
    m.resumeLoaded = true
    m.resumeSeconds = 0.0
    resume = jget(json, "resume", invalid)
    if resume <> invalid then
        savedPos = asFloat(jget(resume, "positionSeconds", 0.0), 0.0)
        savedDur = asFloat(jget(resume, "durationSeconds", 0.0), 0.0)
        if savedPos > 1.0 then
            if savedDur <= 0.0 or savedPos < savedDur - 15.0 then m.resumeSeconds = savedPos
        end if
    end if
    if m.audioResumeOverride > 1.0 then
        m.resumeSeconds = m.audioResumeOverride
        m.audioResumeOverride = 0.0
    end if
    if m.phase = "countdown" and m.play <> invalid then
        m.playerEpisode.text = m.playerEpisode.text + " · " + m.S.resumeWillContinue + " " + Int(m.resumeSeconds).ToStr() + " s"
    end if
    tryStartFeature()
end sub

sub onCountdownTick()
    if m.view <> "player" or m.phase <> "countdown" or m.play = invalid then
        m.countdownTimer.control = "stop"
        return
    end if
    elapsed = m.countdownStart.TotalSeconds()
    remaining = m.etaSeconds - Int(elapsed)
    if remaining < 0 then remaining = 0

    if remaining <> m.lastRemaining then
        m.lastRemaining = remaining
        m.playerCountdown.text = countdownText(remaining, m.trailerStarted)
        if not m.trailerStarted and remaining > 0 and remaining > 4 and remaining <= 25 then
            startTrailerIfPossible()
        end if
    end if

    if remaining <= 0 and not m.countdownDone then
        m.countdownDone = true
        m.phase = "waiting"
        m.countdownTimer.control = "stop"
        m.playerCountdown.text = m.S.countdownStarting
        tryStartFeature()
    end if
end sub

sub startTrailerIfPossible()
    trailerUrl = asString(jget(m.play, "trailerUrl", ""), "")
    trailerCached = asBool(jget(m.play, "trailerCached", false), false)
    if trailerUrl = "" or not trailerCached then return
    m.trailerStarted = true
    content = CreateObject("roSGNode", "ContentNode")
    content.url = absoluteUrl(trailerUrl)
    content.streamFormat = "mp4"
    m.trailerVideo.content = content
    m.trailerVideo.mute = true
    m.trailerVideo.visible = true
    m.trailerVideo.control = "play"
end sub

sub tryStartFeature()
    if m.play = invalid then return
    if not m.countdownDone or not m.resumeLoaded or not m.subtitlesLoaded or m.featureStarted then return
    if m.phase <> "waiting" then return
    hls = asString(jget(m.play, "hlsUrl", ""), "")
    if hls = "" then
        showPlayerMessage(m.S.hlsMissing)
        return
    end if

    m.countdownTimer.control = "stop"
    m.trailerVideo.control = "stop"
    m.trailerVideo.visible = false
    m.playBackdrop.visible = false
    m.playerOverlay.visible = false

    content = CreateObject("roSGNode", "ContentNode")
    content.url = absoluteUrl(hls)
    content.streamFormat = "hls"
    content.Title = asString(jget(m.playDetail, "title", ""), "")
    if m.playEpisode <> invalid then content.Description = episodeLabel(m.playEpisode)
    if m.resumeSeconds > 1.0 then content.PlayStart = m.resumeSeconds
    if m.subtitleTracks <> invalid and m.subtitleTracks.Count() > 0 then content.SubtitleTracks = m.subtitleTracks
    m.featureVideo.content = content
    m.featureVideo.visible = true
    m.featureVideo.control = "play"
    m.featureVideo.setFocus(true)
    m.featureStarted = true
    m.phase = "playing"
    m.saveTimer.control = "start"
end sub

sub onSaveTick()
    if m.view <> "player" or m.phase <> "playing" or m.play = invalid then return
    state = asString(m.featureVideo.state, "")
    if state = "playing" or state = "paused" then
        savedPos = asFloat(m.featureVideo.position, 0.0)
        savedDur = asFloat(m.featureVideo.duration, 0.0)
        if savedPos > 1.0 and savedDur > 1.0 and m.apiTask.state <> "run" then
            bodyJson = "{" + jsonQuote("titleId") + ":" + jsonQuote(asString(jget(m.play, "titleId", ""), ""))
            bodyJson = bodyJson + "," + jsonQuote("positionSeconds") + ":" + savedPos.ToStr()
            bodyJson = bodyJson + "," + jsonQuote("durationSeconds") + ":" + savedDur.ToStr()
            episodeId = asString(jget(m.play, "episodeId", ""), "")
            if episodeId <> "" then bodyJson = bodyJson + "," + jsonQuote("episodeId") + ":" + jsonQuote(episodeId)
            bodyJson = bodyJson + "}"
            apiRequest("save", "POST", "/api/resume", "", bodyJson)
        end if
    end if
end sub

sub onHeartbeatTick()
    if m.view <> "player" or m.play = invalid then return
    playId = asString(jget(m.play, "playId", ""), "")
    if playId = "" then return
    apiRequest("heartbeat", "POST", "/api/play/" + escapeUrl(playId) + "/heartbeat", "", "{}")
end sub

sub onFeatureState()
    state = asString(m.featureVideo.state, "")
    if state = "finished" and m.view = "player" then
        handlePlaybackFinished()
    else if state = "error" and m.view = "player" then
        msg = asString(m.featureVideo.errorMsg, "")
        extra = asString(m.featureVideo.errorStr, "")
        showPlayerMessage(m.S.videoError + " " + msg + " " + extra)
    end if
end sub

function nextEpisodeInDetail(detail, episode) as Object
    if detail = invalid or episode = invalid then return invalid
    targetId = asString(jget(episode, "id", ""), "")
    all = []
    seasons = asArray(jget(detail, "seasons", invalid))
    for each season in seasons
        for each ep in asArray(jget(season, "episodes", invalid))
            all.Push(ep)
        end for
    end for
    for i = 0 to all.Count() - 1
        if asString(jget(all[i], "id", ""), "") = targetId then
            if i < all.Count() - 1 then return all[i + 1]
            return invalid
        end if
    end for
    return invalid
end function

sub handlePlaybackFinished()
    detail = m.playDetail
    ep = m.playEpisode
    nextEp = invalid
    if detail <> invalid and ep <> invalid then nextEp = nextEpisodeInDetail(detail, ep)
    if nextEp = invalid then
        returnFromPlayback(true)
        return
    end if
    release = jget(m.play, "release", invalid)
    prov = asString(jget(release, "provider", ""), "")
    qual = asString(jget(release, "quality", ""), "")
    audio = jget(release, "audio", invalid)
    lang = asString(jget(audio, "language", ""), "")
    cleanupPlayback(true)
    m.currentDetail = detail
    m.currentEpisode = nextEp
    m.preferProvider = prov
    m.preferQuality = qual
    m.preferAudioLanguage = lang
    m.playRequestPending = false
    requestPlay("")
end sub

sub returnFromPlayback(saveResume as Boolean)
    detail = m.playDetail
    ep = m.playEpisode
    cleanupPlayback(saveResume)
    if detail <> invalid then
        if ep <> invalid then
            showEpisodeView(detail, ep)
        else
            showDetail(detail)
        end if
    else
        showBrowse()
    end if
end sub

sub showPlayerMessage(text as String)
    m.saveTimer.control = "stop"
    m.phase = "error"
    m.playerOverlay.visible = true
    m.playerCountdown.text = text
    m.playerHint.text = m.S.playerHint
end sub

sub cleanupPlayback(saveResume as Boolean)
    if m.play = invalid then
        m.playerView.visible = false
        return
    end if
    playId = asString(jget(m.play, "playId", ""), "")
    savedPos = 0.0
    savedDur = 0.0
    includeResume = false
    videoState = asString(m.featureVideo.state, "")
    if m.featureStarted then
        fetchedPos = asFloat(m.featureVideo.position, 0.0)
        fetchedDur = asFloat(m.featureVideo.duration, 0.0)
        if videoState = "finished" and fetchedDur > 1.0 then
            savedPos = fetchedDur
            savedDur = fetchedDur
            includeResume = saveResume
        else if fetchedPos > 1.0 and fetchedDur > 1.0 then
            savedPos = fetchedPos
            savedDur = fetchedDur
            includeResume = saveResume
        end if
    end if

    m.countdownTimer.control = "stop"
    m.saveTimer.control = "stop"
    if m.heartbeatTimer <> invalid then m.heartbeatTimer.control = "stop"
    state = asString(m.featureVideo.state, "")
    if state <> "none" and state <> "stopped" and state <> "finished" then
        m.featureVideo.control = "stop"
    end if
    if asString(m.trailerVideo.state, "") <> "none" and asString(m.trailerVideo.state, "") <> "stopped" then
        m.trailerVideo.control = "stop"
    end if
    m.trailerVideo.visible = false
    m.featureVideo.visible = false
    m.playBackdrop.visible = false
    m.playerOverlay.visible = true
    m.playerView.visible = false

    sendStop(playId, savedPos, savedDur, includeResume)

    m.play = invalid
    m.playDetail = invalid
    m.playEpisode = invalid
    m.phase = "none"
    m.featureStarted = false
    m.trailerStarted = false
    m.countdownDone = false
    m.resumeLoaded = false
    m.subtitlesLoaded = false
    m.subtitleTracks = []
end sub

sub sendStop(playId as String, position as Float, duration as Float, includeResume as Boolean)
    if playId = "" then return
    bodyJson = "{}"
    if includeResume and position > 1.0 and duration > 1.0 then
        bodyJson = "{" + jsonQuote("positionSeconds") + ":" + position.ToStr() + "," + jsonQuote("durationSeconds") + ":" + duration.ToStr()
        if m.profileUsername <> "" then
            bodyJson = bodyJson + "," + jsonQuote("profile") + ":" + jsonQuote(m.profileUsername)
        end if
        bodyJson = bodyJson + "}"
    end if
    m.stopTask.kind = "stop"
    m.stopTask.method = "POST"
    m.stopTask.url = m.serverUrl + "/api/play/" + escapeUrl(playId) + "/stop"
    m.stopTask.body = bodyJson
    m.stopTask.profile = asString(m.profileUsername, "")
    m.stopTask.pin = asString(m.profilePin, "")
    m.stopTask.accountToken = asString(m.accountToken, "")
    m.stopTask.control = "RUN"
end sub

' ---------------------------------------------------------------------------
' Teclas del control remoto
' ---------------------------------------------------------------------------

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if m.top.dialog <> invalid then return false

    if key = "options" or key = "info" then
        if m.view = "settings" then
            showBrowse()
            return true
        else if m.view <> "player" then
            showSettings()
            return true
        end if
    end if

    if key = "back" then
        if m.view = "browse" then
            return false
        else if m.view = "settings" then
            showBrowse()
            return true
        else if m.view = "episode" then
            showDetail(m.currentDetail)
            return true
        else if m.view = "detail" then
            showBrowse()
            return true
        else if m.view = "releases" then
            returnFromReleases()
            return true
        else if m.view = "player" then
            if m.playerMenu.visible then
                closePlayerMenu()
            else
                openPlayerMenu()
            end if
            return true
        end if
        return false
    end if

    if m.view = "browse" then
        if m.navList.hasFocus() then
            if key = "down" then
                if m.rows.Count() > 0 then
                    m.rowList.setFocus(true)
                    onRowItemFocused()
                end if
                return true
            else if key = "up" or key = "left" or key = "right" then
                return true
            end if
        else if key = "up" and m.rowList.hasFocus() then
            m.navList.setFocus(true)
            return true
        end if
    else if m.view = "detail" then
        if m.detailActionList.hasFocus() then
            if key = "down" then
                if m.seasonList.visible then
                    m.seasonList.setFocus(true)
                    return true
                else if m.episodeList.visible then
                    m.episodeList.setFocus(true)
                    return true
                end if
            else if key = "up" then
                return true
            end if
        else if m.seasonList.visible and m.seasonList.hasFocus() then
            if key = "up" then
                m.detailActionList.setFocus(true)
                return true
            else if key = "down" then
                if m.episodes.Count() > 0 then
                    m.episodeList.setFocus(true)
                    return true
                end if
            end if
        else if m.episodeList.visible and m.episodeList.hasFocus() then
            if key = "up" then
                focused = 0
                if m.episodeList.itemFocused <> invalid then focused = asInt(m.episodeList.itemFocused, 0)
                if focused <= 0 and m.seasonList.visible then
                    m.seasonList.setFocus(true)
                    return true
                end if
            end if
        end if
    else if m.view = "episode" and m.detailActionList.hasFocus() then
        if key = "up" or key = "down" then return true
    end if
    return false
end function
