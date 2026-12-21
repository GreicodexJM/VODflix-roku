sub init()
    m.S = S()
    loadSettings()
    setupNodes()
    setupObservers()
    applyStrings()

    m.view = "browse"
    m.apiBusy = false
    m.catalogQuery = ""
    m.catalogType = ""
    m.catalogPage = 0
    m.catalogTotalPages = 0
    m.catalogAppending = false
    m.catalogItems = []
    m.episodes = []
    m.releaseItems = []
    m.currentDetail = invalid
    m.currentEpisode = invalid
    m.play = invalid
    m.playDetail = invalid
    m.playEpisode = invalid
    m.playRequestPending = false
    m.phase = "none"
    m.trailerStarted = false
    m.featureStarted = false
    m.resumeLoaded = false
    m.resumeSeconds = 0.0
    m.countdownDone = false
    m.etaSeconds = 0
    m.lastRemaining = -1
    m.countdownStart = CreateObject("roTimespan")
    m.keyboardMode = ""

    m.browseView.visible = true
    m.detailView.visible = false
    m.releasesView.visible = false
    m.settingsView.visible = false
    m.playerView.visible = false

    requestCatalog(1, false)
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
    m.browseView = m.top.findNode("browseView")
    m.detailView = m.top.findNode("detailView")
    m.releasesView = m.top.findNode("releasesView")
    m.settingsView = m.top.findNode("settingsView")
    m.playerView = m.top.findNode("playerView")

    m.browseTitle = m.top.findNode("browseTitle")
    m.browseSubtitle = m.top.findNode("browseSubtitle")
    m.browseStatus = m.top.findNode("browseStatus")
    m.btnSearch = m.top.findNode("btnSearch")
    m.btnMovies = m.top.findNode("btnMovies")
    m.btnSeries = m.top.findNode("btnSeries")
    m.btnAll = m.top.findNode("btnAll")
    m.btnMore = m.top.findNode("btnMore")
    m.btnSettings = m.top.findNode("btnSettings")
    m.posterGrid = m.top.findNode("posterGrid")

    m.detailBack = m.top.findNode("detailBack")
    m.detailTitle = m.top.findNode("detailTitle")
    m.detailPoster = m.top.findNode("detailPoster")
    m.detailMeta = m.top.findNode("detailMeta")
    m.detailOverview = m.top.findNode("detailOverview")
    m.moviePlayButton = m.top.findNode("moviePlayButton")
    m.episodesLabel = m.top.findNode("episodesLabel")
    m.episodeList = m.top.findNode("episodeList")

    m.releasesBack = m.top.findNode("releasesBack")
    m.releasesTitle = m.top.findNode("releasesTitle")
    m.releasesEpisode = m.top.findNode("releasesEpisode")
    m.releasesStatus = m.top.findNode("releasesStatus")
    m.releaseList = m.top.findNode("releaseList")

    m.settingsTitle = m.top.findNode("settingsTitle")
    m.settingsServer = m.top.findNode("settingsServer")
    m.settingsAuth = m.top.findNode("settingsAuth")
    m.settingsHelp = m.top.findNode("settingsHelp")
    m.btnEditServer = m.top.findNode("btnEditServer")
    m.btnUsername = m.top.findNode("btnUsername")
    m.btnPassword = m.top.findNode("btnPassword")
    m.btnAudioPref = m.top.findNode("btnAudioPref")
    m.btnSettingsBack = m.top.findNode("btnSettingsBack")

    m.playBackdrop = m.top.findNode("playBackdrop")
    m.trailerVideo = m.top.findNode("trailerVideo")
    m.featureVideo = m.top.findNode("featureVideo")
    m.playerOverlay = m.top.findNode("playerOverlay")
    m.playerTitle = m.top.findNode("playerTitle")
    m.playerEpisode = m.top.findNode("playerEpisode")
    m.playerCountdown = m.top.findNode("playerCountdown")
    m.playerHint = m.top.findNode("playerHint")

    m.countdownTimer = m.top.findNode("countdownTimer")
    m.saveTimer = m.top.findNode("saveTimer")
    m.apiTask = m.top.findNode("apiTask")
    m.stopTask = m.top.findNode("stopTask")
end sub

sub setupObservers()
    m.btnSearch.observeField("buttonSelected", "onSearchButton")
    m.btnMovies.observeField("buttonSelected", "onMoviesButton")
    m.btnSeries.observeField("buttonSelected", "onSeriesButton")
    m.btnAll.observeField("buttonSelected", "onAllButton")
    m.btnMore.observeField("buttonSelected", "onMoreButton")
    m.btnSettings.observeField("buttonSelected", "onSettingsButton")
    m.posterGrid.observeField("itemSelected", "onPosterSelected")

    m.detailBack.observeField("buttonSelected", "onDetailBack")
    m.moviePlayButton.observeField("buttonSelected", "onMoviePlay")
    m.episodeList.observeField("itemSelected", "onEpisodeSelected")

    m.releasesBack.observeField("buttonSelected", "onReleasesBack")
    m.releaseList.observeField("itemSelected", "onReleaseSelected")

    m.btnEditServer.observeField("buttonSelected", "onEditServer")
    m.btnUsername.observeField("buttonSelected", "onEditUsername")
    m.btnPassword.observeField("buttonSelected", "onEditPassword")
    m.btnAudioPref.observeField("buttonSelected", "onCycleAudio")
    m.btnSettingsBack.observeField("buttonSelected", "onSettingsBack")

    m.apiTask.observeField("response", "onApiResponse")
    m.countdownTimer.observeField("fire", "onCountdownTick")
    m.saveTimer.observeField("fire", "onSaveTick")
    m.featureVideo.observeField("state", "onFeatureState")
end sub

sub applyStrings()
    m.browseTitle.text = m.S.appTitle
    m.browseSubtitle.text = m.S.browseSubtitle
    m.browseStatus.text = m.S.loadingCatalog
    m.btnSearch.text = m.S.search
    m.btnMovies.text = m.S.movies
    m.btnSeries.text = m.S.series
    m.btnAll.text = m.S.all
    m.btnMore.text = m.S.more
    m.btnSettings.text = m.S.settings
    m.detailBack.text = m.S.back
    m.moviePlayButton.text = m.S.chooseSource
    m.episodesLabel.text = m.S.episodes
    m.releasesBack.text = m.S.back
    m.releasesStatus.text = m.S.loadingReleases
    m.settingsTitle.text = m.S.settingsTitle
    m.btnEditServer.text = m.S.editServer
    m.btnUsername.text = m.S.usernameLabel
    m.btnPassword.text = m.S.passwordLabel
    m.btnSettingsBack.text = m.S.back
    m.settingsHelp.text = m.S.settingsHelp
    m.playerHint.text = m.S.playerHint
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

function absoluteUrl(path)
    p = asString(path, "")
    if p = "" then return ""
    if Left(p, 7) = "http://" or Left(p, 8) = "https://" then return p
    if Left(p, 1) <> "/" then p = "/" + p
    return m.serverUrl + p
end function

function escapeUrl(value as String) as String
    xfer = CreateObject("roUrlTransfer")
    return xfer.Escape(value)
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
    if conf = "alta" then return m.S.filenameShort + " (" + conf + ")"
    if conf = "media" then return m.S.filenameShort + " (" + conf + ")"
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
' Llamadas al servidor
' ---------------------------------------------------------------------------

function apiRequest(kind as String, method as String, path as String, query as String, body) as Boolean
    if m.apiTask.state = "run" then return false
    m.apiTask.kind = kind
    m.apiTask.method = method
    m.apiTask.url = m.serverUrl + path + query
    m.apiTask.username = asString(m.username, "")
    m.apiTask.password = asString(m.password, "")
    if body = invalid then
        m.apiTask.body = ""
    else
        m.apiTask.body = FormatJson(body)
    end if
    m.apiTask.control = "RUN"
    return true
end function

sub onApiResponse()
    resp = ParseJson(asString(m.apiTask.response, ""))
    if type(resp) <> "roAssociativeArray" then return
    kind = asString(jget(resp, "kind", ""), "")
    if not asBool(jget(resp, "ok", false), false) then
        handleApiError(kind, resp)
        return
    end if
    json = jget(resp, "json", invalid)
    if kind = "catalog" then
        onCatalog(json)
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

sub handleApiError(kind as String, resp)
    if kind = "save" or kind = "stop" then return
    msg = apiErrorMessage(resp)
    if kind = "catalog" then
        m.browseStatus.text = m.S.errorPrefix + msg
        if m.catalogItems.Count() = 0 then m.btnSearch.setFocus(true)
    else if kind = "detail" then
        m.detailTitle.text = m.S.errorPrefix + msg
        m.detailOverview.text = ""
        m.detailBack.setFocus(true)
    else if kind = "releases" then
        m.playRequestPending = false
        m.releasesStatus.text = m.S.errorPrefix + msg
        m.releaseList.visible = false
        m.releasesBack.setFocus(true)
    else if kind = "play" then
        m.playRequestPending = false
        m.releasesStatus.text = m.S.errorPrefix + msg
        if m.releaseItems.Count() > 0 then
            m.releaseList.visible = true
            m.releaseList.setFocus(true)
        else
            m.releasesBack.setFocus(true)
        end if
    else if kind = "resume" then
        m.resumeLoaded = true
        m.resumeSeconds = 0.0
        tryStartFeature()
    end if
end sub

' ---------------------------------------------------------------------------
' Catálogo
' ---------------------------------------------------------------------------

sub requestCatalog(page as Integer, append as Boolean)
    query = "?page=" + page.ToStr()
    if m.catalogQuery <> "" then query = query + "&q=" + escapeUrl(m.catalogQuery)
    if m.catalogType <> "" then query = query + "&type=" + m.catalogType
    m.catalogAppending = append
    m.browseStatus.text = m.S.loadingCatalog
    if not apiRequest("catalog", "GET", "/api/catalog", query, invalid) then
        m.browseStatus.text = m.S.connectionError
    end if
end sub

sub onCatalog(json)
    items = jget(json, "results", invalid)
    if type(items) <> "roArray" then
        m.browseStatus.text = m.S.connectionError
        return
    end if
    if not m.catalogAppending then m.catalogItems = []
    for each item in items
        m.catalogItems.Push(item)
    end for
    m.catalogPage = asInt(jget(json, "page", 1), 1)
    m.catalogTotalPages = asInt(jget(json, "totalPages", 0), 0)
    total = asInt(jget(json, "totalResults", m.catalogItems.Count()), m.catalogItems.Count())

    if m.catalogItems.Count() = 0 then
        m.posterGrid.content = invalid
        m.browseStatus.text = m.S.emptyCatalog
        m.btnSearch.setFocus(true)
        return
    end if

    if m.catalogQuery <> "" then
        m.browseStatus.text = m.S.resultsWord + " " + total.ToStr() + " · «" + m.catalogQuery + "»"
    else
        m.browseStatus.text = total.ToStr() + " " + m.S.titlesWord
    end if

    content = CreateObject("roSGNode", "ContentNode")
    for each item in m.catalogItems
        node = content.CreateChild("ContentNode")
        poster = absoluteUrl(jget(item, "posterUrl", ""))
        if poster <> "" then node.HDPosterUrl = poster
        node.Title = asString(jget(item, "title", ""), "")
    end for
    m.posterGrid.content = content
    if m.view = "browse" then m.posterGrid.setFocus(true)
end sub

sub onPosterSelected()
    idx = m.posterGrid.itemSelected
    if idx < 0 or idx >= m.catalogItems.Count() then return
    item = m.catalogItems[idx]
    openDetail(asString(jget(item, "id", ""), ""))
end sub

sub onSearchButton()
    openKeyboard(m.S.searchTitle, m.catalogQuery, "search")
end sub

sub onMoviesButton()
    m.catalogType = "movie"
    requestCatalog(1, false)
end sub

sub onSeriesButton()
    m.catalogType = "series"
    requestCatalog(1, false)
end sub

sub onAllButton()
    m.catalogType = ""
    requestCatalog(1, false)
end sub

sub onMoreButton()
    if m.catalogPage < m.catalogTotalPages then
        requestCatalog(m.catalogPage + 1, true)
    else
        m.browseStatus.text = m.S.noMore
    end if
end sub

sub onSettingsButton()
    showSettings()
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
        m.catalogItems = []
        m.catalogPage = 0
        m.posterGrid.content = invalid
        showBrowse()
        requestCatalog(1, false)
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
    end if
end sub

sub saveServerUrl(text as String)
    m.serverUrl = normalizeServerUrl(text)
    persistSetting("serverUrl", m.serverUrl)
    m.catalogQuery = ""
    m.catalogType = ""
    m.catalogItems = []
    m.catalogPage = 0
    m.catalogTotalPages = 0
    m.posterGrid.content = invalid
    if m.view = "browse" then requestCatalog(1, false)
end sub

' ---------------------------------------------------------------------------
' Vistas
' ---------------------------------------------------------------------------

sub hideAllViews()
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
    if m.catalogItems.Count() > 0 then
        m.posterGrid.setFocus(true)
    else
        m.btnSearch.setFocus(true)
    end if
end sub

sub openDetail(titleId as String)
    if titleId = "" then return
    m.currentItemId = titleId
    m.currentDetail = invalid
    m.currentEpisode = invalid
    m.episodes = []
    hideAllViews()
    m.view = "detail"
    m.detailView.visible = true
    m.detailTitle.text = m.S.loadingTitle
    m.detailMeta.text = ""
    m.detailOverview.text = ""
    m.detailPoster.uri = ""
    m.moviePlayButton.visible = false
    m.episodesLabel.visible = false
    m.episodeList.visible = false
    m.detailBack.setFocus(true)
    apiRequest("detail", "GET", "/api/title/" + escapeUrl(titleId), "", invalid)
end sub

sub onDetail(json)
    if type(json) <> "roAssociativeArray" then
        m.detailTitle.text = m.S.connectionError
        return
    end if
    m.currentDetail = json
    m.episodes = []
    populateDetail(json)
    m.view = "detail"
    m.detailView.visible = true
    if asString(jget(json, "type", "movie"), "movie") = "series" then
        if m.episodes.Count() > 0 then
            m.episodeList.setFocus(true)
        else
            m.detailBack.setFocus(true)
        end if
    else
        m.moviePlayButton.setFocus(true)
    end if
end sub

sub showDetail(detail)
    if detail = invalid then
        showBrowse()
        return
    end if
    m.currentDetail = detail
    hideAllViews()
    m.view = "detail"
    m.detailView.visible = true
    populateDetail(detail)
    if asString(jget(detail, "type", "movie"), "movie") = "series" then
        if m.episodes.Count() > 0 then
            m.episodeList.setFocus(true)
        else
            m.detailBack.setFocus(true)
        end if
    else
        m.moviePlayButton.setFocus(true)
    end if
end sub

sub populateDetail(detail)
    m.detailTitle.text = asString(jget(detail, "title", ""), "")
    poster = asString(jget(detail, "posterUrl", ""), "")
    m.detailPoster.uri = absoluteUrl(poster)
    m.detailBack.text = m.S.back

    metaParts = []
    year = asInt(jget(detail, "year", 0), 0)
    if year > 0 then metaParts.Push(year.ToStr())
    runtime = asInt(jget(detail, "runtime", 0), 0)
    if runtime > 0 then metaParts.Push(runtime.ToStr() + " min")
    vote = asFloat(jget(detail, "voteAverage", 0), 0.0)
    if vote > 0 then metaParts.Push("★ " + vote.ToStr())
    if asString(jget(detail, "type", "movie"), "movie") = "series" then
        metaParts.Push(asInt(jget(detail, "seasonCount", 0), 0).ToStr() + " temporadas · " + asInt(jget(detail, "episodeCount", 0), 0).ToStr() + " episodios")
    end if
    metaText = ""
    for each part in metaParts
        if metaText <> "" then metaText = metaText + "  ·  "
        metaText = metaText + part
    end for
    m.detailMeta.text = metaText

    genres = asArray(jget(detail, "genres", invalid))
    genreText = ""
    for each g in genres
        name = asString(jget(g, "name", ""), "")
        if name <> "" then
            if genreText <> "" then genreText = genreText + " / "
            genreText = genreText + name
        end if
    end for
    overview = asString(jget(detail, "overview", ""), "")
    if overview = "" then overview = m.S.sinopsis
    if genreText <> "" then overview = genreText + "\n\n" + overview
    m.detailOverview.text = overview

    if asString(jget(detail, "type", "movie"), "movie") = "series" then
        m.moviePlayButton.visible = false
        m.episodesLabel.visible = true
        m.episodeList.visible = true
        buildEpisodeList(detail)
    else
        m.moviePlayButton.visible = true
        m.episodesLabel.visible = false
        m.episodeList.visible = false
        m.episodeList.content = invalid
    end if
end sub

sub buildEpisodeList(detail)
    m.episodes = []
    content = CreateObject("roSGNode", "ContentNode")
    seasons = asArray(jget(detail, "seasons", invalid))
    for each season in seasons
        episodes = asArray(jget(season, "episodes", invalid))
        for each ep in episodes
            m.episodes.Push(ep)
            node = content.CreateChild("ContentNode")
            node.title = episodeLabel(ep)
        end for
    end for
    m.episodeList.content = content
    m.episodeList.jumpToItem = 0
end sub

sub onDetailBack()
    showBrowse()
end sub

sub onMoviePlay()
    if m.currentDetail <> invalid then openReleases(m.currentDetail, invalid)
end sub

sub onEpisodeSelected()
    idx = m.episodeList.itemSelected
    if idx < 0 or idx >= m.episodes.Count() then return
    if m.currentDetail <> invalid then openReleases(m.currentDetail, m.episodes[idx])
end sub

' ---------------------------------------------------------------------------
' Fuentes
' ---------------------------------------------------------------------------

sub openReleases(detail, episode)
    m.currentDetail = detail
    m.currentEpisode = episode
    m.releaseItems = []
    m.playRequestPending = false
    hideAllViews()
    m.view = "releases"
    m.releasesView.visible = true
    m.releasesTitle.text = asString(jget(detail, "title", ""), "")
    if episode <> invalid then
        m.releasesEpisode.text = episodeLabel(episode)
    else
        m.releasesEpisode.text = m.S.movieLabel
    end if
    m.releasesStatus.text = m.S.loadingReleases
    m.releaseList.visible = false
    m.releaseList.content = invalid
    m.releasesBack.setFocus(true)

    titleId = asString(jget(detail, "id", ""), "")
    query = "?"
    if episode <> invalid then query = query + "episodeId=" + escapeUrl(asString(jget(episode, "id", ""), "")) + "&"
    pref = preferredAudioQuery()
    if pref <> "" then query = query + "preferredAudio=" + escapeUrl(pref)
    apiRequest("releases", "GET", "/api/title/" + escapeUrl(titleId) + "/releases", query, invalid)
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
        line1 = quality + " · " + audioLabel + " · " + audioConfidenceText(audio)
        line2 = asInt(jget(release, "seeders", 0), 0).ToStr() + " " + m.S.seedsShort + " · " + formatBytes(asFloat(jget(release, "sizeBytes", 0), 0.0)) + " · " + etaText(release)
        node = content.CreateChild("ContentNode")
        node.title = line1 + "  |  " + line2
    end for
    m.releaseList.content = content
    m.releaseList.jumpToItem = 0

    if m.releaseItems.Count() = 0 then
        status = jget(json, "indexerStatus", invalid)
        msg = asString(jget(status, "message", ""), "")
        if msg = "" then msg = m.S.noReleases
        m.releasesStatus.text = msg
        m.releaseList.visible = false
        m.releasesBack.setFocus(true)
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

sub requestPlay(releaseId as String)
    if releaseId = "" or m.currentDetail = invalid then return
    m.playRequestPending = true
    m.releasesStatus.text = m.S.loadingPlay
    body = {
        titleId: asString(jget(m.currentDetail, "id", ""), "")
        releaseId: releaseId
        client: "roku"
    }
    if m.currentEpisode <> invalid then
        body.episodeId = asString(jget(m.currentEpisode, "id", ""), "")
    end if
    if not apiRequest("play", "POST", "/api/play", "", body) then
        m.playRequestPending = false
        m.releasesStatus.text = m.S.connectionError
    end if
end sub

sub onReleasesBack()
    showDetail(m.currentDetail)
end sub

' ---------------------------------------------------------------------------
' Ajustes
' ---------------------------------------------------------------------------

sub showSettings()
    hideAllViews()
    m.view = "settings"
    m.settingsView.visible = true
    m.settingsServer.text = "Servidor: " + m.serverUrl
    userText = m.S.notSet
    if asString(m.username, "") <> "" then userText = m.username
    passText = m.S.notSet
    if asString(m.password, "") <> "" then passText = "••••••••"
    m.settingsAuth.text = m.S.authHint + "  " + m.S.usernameLabel + ": " + userText + " · " + m.S.passwordLabel + ": " + passText
    m.btnAudioPref.text = m.S.audioPreferred + ": " + audioPreferenceLabel(m.preferredAudio)
    m.btnEditServer.setFocus(true)
end sub

sub onEditServer()
    openKeyboard(m.S.serverDialogTitle, m.serverUrl, "server")
end sub

sub onEditUsername()
    openKeyboard(m.S.usernameLabel, asString(m.username, ""), "username")
end sub

sub onEditPassword()
    openKeyboard(m.S.passwordLabel, asString(m.password, ""), "password")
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
    m.btnAudioPref.text = m.S.audioPreferred + ": " + audioPreferenceLabel(m.preferredAudio)
end sub

sub onSettingsBack()
    showBrowse()
end sub

' ---------------------------------------------------------------------------
' Reproducción
' ---------------------------------------------------------------------------

sub onPlay(json)
    m.playRequestPending = false
    if type(json) <> "roAssociativeArray" then
        m.releasesStatus.text = m.S.connectionError
        m.releasesBack.setFocus(true)
        return
    end if
    hls = asString(jget(json, "hlsUrl", ""), "")
    if hls = "" then
        m.releasesStatus.text = m.S.hlsMissing
        m.releasesBack.setFocus(true)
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

sub startPlayback(play)
    m.trailerStarted = false
    m.featureStarted = false
    m.resumeLoaded = false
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
    if not apiRequest("resume", "GET", "/api/resume", query, invalid) then
        m.resumeLoaded = true
        m.resumeSeconds = 0.0
        tryStartFeature()
    end if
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
    if not m.countdownDone or not m.resumeLoaded or m.featureStarted then return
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
            body = {
                titleId: asString(jget(m.play, "titleId", ""), "")
                positionSeconds: savedPos
                durationSeconds: savedDur
            }
            episodeId = asString(jget(m.play, "episodeId", ""), "")
            if episodeId <> "" then body.episodeId = episodeId
            apiRequest("save", "POST", "/api/resume", "", body)
        end if
    end if
end sub

sub onFeatureState()
    state = asString(m.featureVideo.state, "")
    if state = "finished" and m.view = "player" then
        detail = m.playDetail
        cleanupPlayback(true)
        if detail <> invalid then showDetail(detail) else showBrowse()
    else if state = "error" and m.view = "player" then
        msg = asString(m.featureVideo.errorMsg, "")
        extra = asString(m.featureVideo.errorStr, "")
        showPlayerMessage(m.S.videoError + " " + msg + " " + extra)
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
    if m.featureStarted then
        fetchedPos = asFloat(m.featureVideo.position, 0.0)
        fetchedDur = asFloat(m.featureVideo.duration, 0.0)
        if fetchedPos > 1.0 and fetchedDur > 1.0 then
            savedPos = fetchedPos
            savedDur = fetchedDur
            includeResume = saveResume
        end if
    end if

    m.countdownTimer.control = "stop"
    m.saveTimer.control = "stop"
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
end sub

sub sendStop(playId as String, position as Float, duration as Float, includeResume as Boolean)
    if playId = "" then return
    body = {}
    if includeResume and position > 1.0 and duration > 1.0 then
        body.positionSeconds = position
        body.durationSeconds = duration
    end if
    m.stopTask.kind = "stop"
    m.stopTask.method = "POST"
    m.stopTask.url = m.serverUrl + "/api/play/" + escapeUrl(playId) + "/stop"
    m.stopTask.body = FormatJson(body)
    m.stopTask.control = "RUN"
end sub

' ---------------------------------------------------------------------------
' Teclas del control remoto
' ---------------------------------------------------------------------------

function onKeyEvent(key as String, press as Boolean) as Boolean
    if not press then return false
    if key <> "back" then return false
    if m.top.dialog <> invalid then return false

    if m.view = "browse" then
        return false
    else if m.view = "settings" then
        showBrowse()
        return true
    else if m.view = "detail" then
        showBrowse()
        return true
    else if m.view = "releases" then
        showDetail(m.currentDetail)
        return true
    else if m.view = "player" then
        detail = m.playDetail
        cleanupPlayback(true)
        if detail <> invalid then showDetail(detail) else showBrowse()
        return true
    end if
    return false
end function
