-- ============================================================
-- ONLINE HIGH QUALITY MUSIC PLAYER CENTER
-- Developer: Aditya Poddar
-- Version 1.0
-- Single file Android Lua app for AndroLua+ (Lua 5.3 + luajava)
--
-- HOW TO RUN THIS FILE
-- 1. Save this file on your phone.
-- 2. Open it in AndroLua+ and press Run.
-- 3. Allow the permissions it asks for: internet, microphone
--    for Voice Search, and audio for the Offline Music Player.
--
-- Every screen is a LuaDialog, the same way the StarMaker
-- Studio app builds its screens. Nothing depends on the
-- activity content view.
--
-- If anything fails at load time the error and the traceback
-- are printed with APP.log(), so they can be read in the
-- AndroLua+ console.
-- ============================================================

-- ============================================================
-- THE VERSION OF THIS FILE.  Everything else reads this one line.
-- ============================================================
local LOCAL_VER = "1.78"

-- ============================================================
-- UPDATE HANDOVER  (this runs before anything else)
-- ============================================================
-- The in-app updater leaves a newer copy in the app's own folder.
-- This copy is the file he taps, so on every launch it looks for
-- that newer copy first, and if there is one it hands over and
-- stops. One file read and one comparison: no network, no sound,
-- no screen, nothing that can slow a normal launch down.
do
  local handedOver = false
  pcall(function()
    local ctx = activity or service
    if not ctx then return end
    local dir = nil
    pcall(function() dir = ctx.getFilesDir() end)
    if not dir then return end
    local path = tostring(dir.getAbsolutePath()) .. "/update.lua"
    local f = io.open(path, "rb")
    if not f then return end
    local text = f:read("*a")
    f:close()
    if not text or #text < 5000 then return end
    if not text:find("Online High Quality Music Player Center", 1, true) then return end
    -- This file's version line, and the older spelling as well, so
    -- a copy from any build can be read.
    local remote = tostring(text:match('local%s+LOCAL_VER%s*=%s*"([^"]+)"')
      or text:match('APP%.VER_NUM%s*=%s*"([^"]+)"') or "")
    if remote == "" then return end

    local function parts(v)
      local t = {}
      for n in tostring(v):gmatch("%d+") do table.insert(t, tonumber(n)) end
      return t
    end
    local a, b = parts(remote), parts(LOCAL_VER)
    if #a == 0 then return end
    local newer = false
    for i = 1, math.max(#a, #b) do
      local x, y = a[i] or 0, b[i] or 0
      if x > y then newer = true; break end
      if x < y then break end
    end
    if not newer then return end

    local loaded, err = pcall(function() dofile(path) end)
    if loaded then
      handedOver = true
      return
    end
    -- It would not load. Throw it away and carry on with this copy,
    -- silently, so he is never left with a dead app.
    pcall(function() os.remove(path) end)
  end)
  if handedOver then return end
end

local okRun, errRun = xpcall(function()

-- Everything below runs inside this protected call.

require "import"

-- Import every class separately, so one missing class cannot
-- stop the whole app. A failure is printed, not thrown.
local function IMP(name)
  local ok = pcall(function() import(name) end)
  if not ok then pcall(function() APP.log("import failed: " .. tostring(name)) end) end
  return ok
end

IMP "android.app.*"
IMP "android.os.*"
IMP "android.widget.*"
IMP "android.view.*"
IMP "android.content.*"
IMP "android.net.Uri"
IMP "android.media.MediaPlayer"
IMP "android.media.AudioManager"
IMP "android.media.ToneGenerator"
IMP "android.media.MediaMetadataRetriever"
IMP "android.media.PlaybackParams"
IMP "android.media.audiofx.Equalizer"
IMP "android.media.audiofx.BassBoost"
IMP "android.media.audiofx.Virtualizer"
IMP "android.media.audiofx.PresetReverb"
IMP "android.media.audiofx.LoudnessEnhancer"
IMP "android.graphics.Color"
IMP "android.graphics.Typeface"
IMP "android.graphics.BitmapFactory"
IMP "android.graphics.drawable.GradientDrawable"
IMP "android.graphics.drawable.ColorDrawable"
IMP "android.text.InputType"
IMP "android.provider.MediaStore"
IMP "android.speech.RecognizerIntent"
IMP "android.speech.SpeechRecognizer"
IMP "android.speech.tts.TextToSpeech"
IMP "android.util.Base64"
IMP "java.io.File"
IMP "java.io.FileOutputStream"
IMP "java.io.BufferedReader"
IMP "java.io.InputStreamReader"
IMP "java.io.ByteArrayOutputStream"
IMP "java.lang.StringBuilder"
IMP "java.net.URL"
IMP "java.net.URLEncoder"
IMP "java.util.Locale"
IMP "java.util.HashMap"
IMP "org.json.JSONObject"
IMP "org.json.JSONArray"

pcall(function()
  StrictMode.setVmPolicy(StrictMode.VmPolicy.Builder().build())
end)

-- Modular global namespaces, same shape as the StarMaker app.
APP   = {}
CFG   = {}
ST    = {}
NET   = {}
MUS   = {}
PLY   = {}
AUDIO = {}
UI    = {}
LIB   = {}
SCR   = {}

APP.ctx = activity or service

-- ============================================================
-- 1. METADATA
-- ============================================================
APP.NAME    = "Online High Quality Music Player Center"
APP.DEV     = "Developer: Aditya Poddar"
APP.VER     = "Version " .. LOCAL_VER
APP.VER_NUM = LOCAL_VER
APP.BUILD   = LOCAL_VER

-- ============================================================
-- UPDATES  (the only two lines you edit to turn this on)
--
-- 1. Make a public repository on GitHub.
-- 2. Put this .lua file in it.
-- 3. Put a file called version.json next to it, containing:
--    {"version":"1.2",
--     "url":"https://raw.githubusercontent.com/USER/REPO/main/OnlineMusicPlayerCenter.lua",
--     "notes":"What is new in this version."}
-- 4. Paste the two raw links below: the version.json link, and
--    the .lua link. Nothing else changes.
--
-- Everyone using the app then gets "Update available" the next
-- time they open it. Leave both empty and the app never checks.
-- A Lua script cannot replace itself, so Update now opens the
-- new file in the browser; he saves it and opens it in AndroLua+.
-- ============================================================
APP.UPDATE_URL   = "https://raw.githubusercontent.com/solutiont838-bot/music-player/main/version.json"   -- https://raw.githubusercontent.com/USER/REPO/main/version.json
APP.DOWNLOAD_URL = "https://raw.githubusercontent.com/solutiont838-bot/music-player/main/OnlineMusicPlayerCenter_v1.78.lua"   -- https://raw.githubusercontent.com/USER/REPO/main/OnlineMusicPlayerCenter.lua

APP.UA = "Mozilla/5.0 (Linux; Android 14; Mobile) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/126.0 Mobile Safari/537.36"

APP.AI_STUDIO_URL = "https://aistudio.google.com/app/apikey"

-- Video samples checked on 1 January 2027: both answer 206 with
-- content type video/mp4.
APP.SAMPLES = {
  { title = "Sintel trailer",        url = "https://media.w3.org/2010/05/sintel/trailer.mp4" },
  { title = "Big Buck Bunny, short", url = "https://test-videos.co.uk/vids/bigbuckbunny/mp4/h264/360/Big_Buck_Bunny_360_10s_1MB.mp4" },
  { title = "Jellyfish, short",      url = "https://test-videos.co.uk/vids/jellyfish/mp4/h264/360/Jellyfish_360_10s_1MB.mp4" }
}

APP.REQ_PERMS = 4201
APP.REQ_VOICE = 4202
APP.REQ_VIDEO = 4203

-- In AndroLua+ a APP.log() call opens a modal Alert box, so this
-- app never prints. Set APP.DEBUG to true to append lines to a
-- log file in the app cache instead; nothing appears on screen.
APP.DEBUG = false
APP.LOG_PATH = nil

function APP.log(msg)
  if not APP.DEBUG then return end
  pcall(function()
    if not APP.LOG_PATH then
      local dir = nil
      pcall(function() dir = APP.ctx.getCacheDir() end)
      APP.LOG_PATH = (dir and tostring(dir) or "/sdcard") .. "/ohqmpc_log.txt"
    end
    local fos = FileOutputStream(APP.LOG_PATH, true)
    local bytes = luajava.bindClass("java.lang.String")(tostring(msg) .. "\n").getBytes("UTF-8")
    fos.write(bytes)
    fos.flush()
    fos.close()
  end)
end

function APP.cls(name)
  local ok, c = pcall(function() return luajava.bindClass(name) end)
  if ok then return c end
  return nil
end

-- Nothing is asked for at start up. The microphone is asked for
-- when Voice Search is pressed, and storage when the Offline
-- player is opened, so the home screen is the first thing seen.
function APP.hasPerm(p)
  if Build.VERSION.SDK_INT < 23 then return true end
  if not activity or not activity.checkSelfPermission then return true end
  local ok, granted = pcall(function()
    return activity.checkSelfPermission(p) == 0
  end)
  if ok then return granted end
  return true
end

function APP.askPerm(p, spokenName)
  if not activity or not activity.requestPermissions then return true end
  if APP.hasPerm(p) then return true end
  pcall(function()
    local arr = luajava.bindClass("java.lang.reflect.Array").newInstance(
      luajava.bindClass("java.lang.String").TYPE, 1)
    arr[0] = p
    activity.requestPermissions(arr, APP.REQ_PERMS)
  end)
  UI.speak("Please allow " .. tostring(spokenName) .. ", then try again.", true)
  return false
end

-- ============================================================
-- 2. PERSISTENT CONFIGURATION
-- ============================================================
-- Defaults are set first, then read from the phone once the
-- context exists, so nothing breaks if the context arrives late.
CFG.prefs          = nil
CFG.editor         = nil
CFG.geminiKey      = ""
CFG.geminiKeyMode  = "query"
CFG.geminiModel    = ""
CFG.geminiWorking  = ""
CFG.isVoiceGuideOn = true
CFG.isVibrationOn  = true
CFG.isSoundOn      = true
CFG.largeTextMode  = false
CFG.uiLang         = "en"
CFG.ttsEnginePkg   = "com.google.android.tts"
CFG.ttsSpeed       = 1.00
CFG.ttsPitch       = 1.00
CFG.lastQuery      = ""
CFG.playSpeed      = 1.0
CFG.bassLevel      = 0
CFG.trebleLevel    = 0
CFG.boostPercent   = 100
CFG.virtLevel      = 0
CFG.reverbPreset   = 0
CFG.eqPreset       = -1
CFG.lastVideoUrl   = ""
CFG.describeLang   = "English"

function CFG.load()
  local p = CFG.prefs
  if not p then return end
  pcall(function()
    CFG.geminiKey      = tostring(p.getString("geminiKey", ""))
    CFG.geminiKeyMode  = tostring(p.getString("geminiKeyMode", "query"))
    CFG.geminiModel    = tostring(p.getString("geminiModel", ""))
    CFG.geminiWorking  = tostring(p.getString("geminiWorking", ""))
    CFG.isVoiceGuideOn = p.getBoolean("isVoiceGuideOn", true)
    CFG.isVibrationOn  = p.getBoolean("isVibrationOn", true)
    CFG.isSoundOn      = p.getBoolean("isSoundOn", true)
    CFG.largeTextMode  = p.getBoolean("largeTextMode", false)
    CFG.ttsEnginePkg   = tostring(p.getString("ttsEnginePkg", "com.google.android.tts"))
    CFG.ttsSpeed       = tonumber(p.getString("ttsSpeed", "1.00")) or 1.00
    CFG.ttsPitch       = tonumber(p.getString("ttsPitch", "1.00")) or 1.00
    CFG.lastQuery      = tostring(p.getString("lastQuery", ""))
    CFG.playSpeed      = tonumber(p.getString("playSpeed", "1.0")) or 1.0
    CFG.bassLevel      = p.getInt("bassLevel", 0)
    CFG.trebleLevel    = p.getInt("trebleLevel", 0)
    CFG.boostPercent   = p.getInt("boostPercent", 100)
    CFG.virtLevel      = p.getInt("virtLevel", 0)
    CFG.reverbPreset   = p.getInt("reverbPreset", 0)
    CFG.eqPreset       = p.getInt("eqPreset", -1)
    CFG.lastVideoUrl   = tostring(p.getString("lastVideoUrl", ""))
    CFG.describeLang   = tostring(p.getString("describeLang", "English"))
  end)
end

function CFG.save()
  local e = CFG.editor
  if not e then return end
  pcall(function()
    e.putString("geminiKey", tostring(CFG.geminiKey or ""))
    e.putString("geminiKeyMode", tostring(CFG.geminiKeyMode or "query"))
    e.putString("geminiModel", tostring(CFG.geminiModel or ""))
    e.putString("geminiWorking", tostring(CFG.geminiWorking or ""))
    e.putBoolean("isVoiceGuideOn", CFG.isVoiceGuideOn == true)
    e.putBoolean("isVibrationOn", CFG.isVibrationOn == true)
    e.putBoolean("isSoundOn", CFG.isSoundOn == true)
    e.putBoolean("largeTextMode", CFG.largeTextMode == true)
    e.putString("ttsEnginePkg", tostring(CFG.ttsEnginePkg or "com.google.android.tts"))
    e.putString("ttsSpeed", string.format("%.2f", tonumber(CFG.ttsSpeed) or 1.00))
    e.putString("ttsPitch", string.format("%.2f", tonumber(CFG.ttsPitch) or 1.00))
    e.putString("lastQuery", tostring(CFG.lastQuery or ""))
    e.putString("playSpeed", string.format("%.2f", tonumber(CFG.playSpeed) or 1.0))
    e.putInt("bassLevel", tonumber(CFG.bassLevel) or 0)
    e.putInt("trebleLevel", tonumber(CFG.trebleLevel) or 0)
    e.putInt("boostPercent", tonumber(CFG.boostPercent) or 100)
    e.putInt("virtLevel", tonumber(CFG.virtLevel) or 0)
    e.putInt("reverbPreset", tonumber(CFG.reverbPreset) or 0)
    e.putInt("eqPreset", tonumber(CFG.eqPreset) or -1)
    e.putString("lastVideoUrl", tostring(CFG.lastVideoUrl or ""))
    e.putString("describeLang", tostring(CFG.describeLang or "English"))
    e.commit()
  end)
end

function CFG.init()
  if CFG.prefs then return true end
  if not APP.ctx then return false end
  local ok = pcall(function()
    CFG.prefs  = APP.ctx.getSharedPreferences("OHQMPC_Prefs_V1", Context.MODE_PRIVATE)
    CFG.editor = CFG.prefs.edit()
  end)
  if not ok or not CFG.prefs then return false end
  CFG.load()
  return true
end

-- ============================================================
-- 3. GLOBAL RUNTIME STATE
-- ============================================================
ST.mainDlg         = nil
ST.curDlg          = nil
ST.activeSubDialogs = {}
ST.isShuttingDown  = false
ST.ttsObj          = nil
ST.ttsReady        = false
ST.installedTtsEngines = {}
ST.pendingSay      = nil
ST.handler         = nil

ST.screen     = "home"
ST.ids        = nil
ST.cur        = nil
ST.queue      = {}
ST.qIndex     = 0
ST.mode       = "audio"
ST.mp         = nil
ST.isPlaying  = false
ST.prepared   = false
ST.duration   = 0
ST.speed      = 1.0
ST.eq         = nil
ST.bass       = nil
ST.virt       = nil
ST.reverb     = nil
ST.loud       = nil
ST.ticking    = false
ST.useBroadcast = false
ST.cmdReceiver = nil
ST.NOTIF_ID   = 8801
ST.CHANNEL    = "ohqmpc_playback"
ST.surface    = nil
ST.surfaceHolder = nil
ST.sr         = nil
ST.exitArmed  = false
ST.lastDescribe = nil
ST.exitArmedAt = 0
ST.toneGen    = nil
ST.playerBackTo = nil
ST.lastResults = nil
ST.lastQuery   = ""
ST.lastLocalTracks = nil
ST.lastVideoTracks = nil
ST.suppressCancel = false
ST.inGoBack   = false
ST.leaving    = false
ST.handingOver = false
ST.exited     = false
ST.updating   = false
ST.switched   = false

-- ============================================================
-- 4. TEXT TO SPEECH  (copied from the StarMaker app)
-- ============================================================
function AUDIO.initTtsEngine(enginePkg, onReady)
  pcall(function()
    if ST.ttsObj then ST.ttsObj.stop(); ST.ttsObj.shutdown(); ST.ttsObj = nil end
  end)
  ST.ttsReady = false
  local pkg = tostring(enginePkg or CFG.ttsEnginePkg or "")
  local listener = luajava.createProxy("android.speech.tts.TextToSpeech$OnInitListener", {
    onInit = function(status)
      if status == TextToSpeech.SUCCESS and ST.ttsObj then
        ST.ttsReady = true
        pcall(function()
          local engList = ST.ttsObj.getEngines()
          if engList and engList.size() > 0 then
            ST.installedTtsEngines = {}
            for i = 0, engList.size() - 1 do
              local ei = engList.get(i)
              table.insert(ST.installedTtsEngines, {
                pkg  = tostring(ei.name),
                name = tostring(ei.label) .. " (" .. tostring(ei.name) .. ")"
              })
            end
          end
          ST.ttsObj.setLanguage(Locale(CFG.uiLang or "en"))
          ST.ttsObj.setSpeechRate(tonumber(CFG.ttsSpeed) or 1.0)
          ST.ttsObj.setPitch(tonumber(CFG.ttsPitch) or 1.0)
        end)
        -- Speak whatever was waiting for the engine.
        if ST.pendingSay then
          local m = ST.pendingSay
          ST.pendingSay = nil
          pcall(function()
            ST.ttsObj.speak(tostring(m), TextToSpeech.QUEUE_FLUSH, nil, "ohqmpc_tts")
          end)
        end
        if onReady then pcall(onReady) end
      end
    end
  })
  -- Use the phone's own default voice engine. Naming an engine
  -- package that is not installed makes Android pop its "install
  -- voice data" alert, and that alert is the box that appears
  -- over the app. The default engine is the one the screen reader
  -- already uses, so it is always there.
  local ok = pcall(function() ST.ttsObj = TextToSpeech(APP.ctx, listener) end)
  if not ok then
    APP.log("default voice engine failed, trying " .. tostring(pkg))
    pcall(function()
      if pkg ~= "" then ST.ttsObj = TextToSpeech(APP.ctx, listener, pkg) end
    end)
  end
end

function UI.speak(text, priority)
  if not text then return end
  if type(text) ~= "string" and type(text) ~= "number" then return end
  if tostring(text) == "" then return end
  if not priority and not CFG.isVoiceGuideOn then return end
  if ST.ttsObj and ST.ttsReady then
    pcall(function()
      pcall(function() ST.ttsObj.setLanguage(Locale("en")) end)
      ST.ttsObj.setSpeechRate(tonumber(CFG.ttsSpeed) or 1.0)
      ST.ttsObj.setPitch(tonumber(CFG.ttsPitch) or 1.0)
      ST.ttsObj.speak(tostring(text), TextToSpeech.QUEUE_FLUSH, nil, "ohqmpc_tts")
    end)
  else
    -- Remember it and say it when the engine reports ready.
    ST.pendingSay = tostring(text)
    pcall(function() if service and service.speak then service.speak(tostring(text)) end end)
  end
end

function UI.speakQueue(text)
  if not text or tostring(text) == "" then return end
  if ST.ttsObj and ST.ttsReady then
    pcall(function()
      ST.ttsObj.speak(tostring(text), TextToSpeech.QUEUE_ADD, nil, "ohqmpc_tts_q")
    end)
  else
    ST.pendingSay = tostring(text)
  end
end

-- Speak a sentence in another language, if the phone's voice has
-- it. Falls back to a short English line when it does not.
function UI.speakLang(text, code, spokenName)
  if not text or tostring(text) == "" then return end
  local spoke = false
  if ST.ttsObj and ST.ttsReady then
    pcall(function()
      local r = ST.ttsObj.setLanguage(Locale(tostring(code)))
      if r ~= -1 and r ~= -2 then
        ST.ttsObj.setSpeechRate(tonumber(CFG.ttsSpeed) or 1.0)
        ST.ttsObj.setPitch(tonumber(CFG.ttsPitch) or 1.0)
        ST.ttsObj.speak(tostring(text), TextToSpeech.QUEUE_FLUSH, nil, "ohqmpc_tts_lang")
        spoke = true
      end
    end)
  end
  if not spoke then
    UI.speak("The voice on this phone cannot speak " .. tostring(spokenName)
      .. ". The translation is written on the screen.", true)
  end
end

function UI.vibrate(ms)
  if not CFG.isVibrationOn then return end
  pcall(function()
    local v = APP.ctx.getSystemService(Context.VIBRATOR_SERVICE)
    if v then v.vibrate(ms or 40) end
  end)
end

function UI.announceScreen(title, hint)
  local msg = tostring(title or "")
  if hint and tostring(hint) ~= "" then msg = msg .. ". " .. tostring(hint) end
  if task then
    pcall(function()
      task(250, function() if not ST.isShuttingDown then UI.speak(msg, true) end end)
    end)
  else
    UI.speak(msg, true)
  end
end

function UI.error(text)
  UI.vibrate(90)
  UI.speak(text, true)
end

-- "3 minutes 20 seconds" is easier to hear than "03:20".
function UI.fmtMs(ms)
  local s = math.floor((tonumber(ms) or 0) / 1000)
  local m = math.floor(s / 60)
  local r = s % 60
  if m <= 0 then return tostring(r) .. " seconds" end
  if r == 0 then return tostring(m) .. " minutes" end
  return tostring(m) .. " minutes " .. tostring(r) .. " seconds"
end

function UI.fmtClock(ms)
  local s = math.floor((tonumber(ms) or 0) / 1000)
  return string.format("%d:%02d", math.floor(s / 60), s % 60)
end

-- A delayed call that works with or without task().
-- True while the app is closing or handing over to a new copy.
-- Only the exit path sets ST.leaving; only the update handover
-- sets ST.handingOver.
function UI.closed()
  return ST.leaving == true or ST.handingOver == true
end

function UI.later(ms, fn)
  -- Once the app is closing, nothing new is scheduled at all, so a
  -- queued callback can never open a screen afterwards.
  if UI.closed() then return end
  if task then
    local ok = pcall(function() task(ms, fn) end)
    if ok then return end
  end
  pcall(fn)
end
-- ============================================================
-- 5. VIEW HELPERS AND ACCESSIBILITY  (same helpers as his app)
-- ============================================================
function UI.dp(n)
  local d = 1
  pcall(function() d = APP.ctx.getResources().getDisplayMetrics().density end)
  return math.floor((tonumber(n) or 0) * d + 0.5)
end

function UI.spSize(baseSp)
  return tostring((tonumber(baseSp) or 15) + (CFG.largeTextMode and 3 or 0)) .. "sp"
end

function UI.applyStyle(view, colorHex, radiusDp)
  if not view then return end
  pcall(function()
    local gd = GradientDrawable()
    gd.setColor(Color.parseColor(colorHex))
    gd.setCornerRadius((radiusDp or 12) * APP.ctx.getResources().getDisplayMetrics().density)
    view.setBackgroundDrawable(gd)
  end)
end

function UI.setDesc(view, desc)
  if view and desc then pcall(function() view.setContentDescription(tostring(desc)) end) end
end

function UI.makeHeading(tv)
  if not tv then return end
  pcall(function()
    tv.setTypeface(Typeface.DEFAULT_BOLD)
    tv.setFocusable(true)
    tv.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_YES)
    pcall(function() tv.setAccessibilityHeading(true) end)
  end)
end

function UI.optimizeAccessibility(view)
  if not view then return end
  pcall(function()
    local cls = tostring(view.getClass().getSimpleName())
    if cls == "ScrollView" then
      view.setFillViewport(true); view.setSmoothScrollingEnabled(true)
      view.setFocusable(false); view.setFocusableInTouchMode(false)
      view.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_YES)
    elseif cls == "LinearLayout" or cls == "FrameLayout" or cls == "RelativeLayout" then
      view.setFocusable(false); view.setFocusableInTouchMode(false)
      view.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_NO)
    elseif cls == "Button" then
      view.setMinimumHeight(math.floor(48 * APP.ctx.getResources().getDisplayMetrics().density))
      view.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_YES)
    elseif cls == "Spinner" or cls == "EditText" or cls == "SeekBar"
        or cls == "TextView" or cls == "ImageView" or cls == "SurfaceView" then
      view.setImportantForAccessibility(View.IMPORTANT_FOR_ACCESSIBILITY_YES)
    end
    if view.getChildCount then
      for i = 0, view.getChildCount() - 1 do
        UI.optimizeAccessibility(view.getChildAt(i))
      end
    end
  end)
end

-- His helper: loadlayout, then make the tree screen reader friendly.
function UI.loadAccessible(tbl, idTable)
  local env = idTable or {}
  if not loadlayout then error("loadlayout is not available") end
  local v = loadlayout(tbl, env)
  UI.optimizeAccessibility(v)
  return v, env
end

-- Short tones through the music stream, the way his own app
-- plays feedback. Quiet and short, so a tick never eats a
-- spoken sentence.
function AUDIO.playSound(kind)
  if not CFG.isSoundOn then return end
  pcall(function()
    if not ST.toneGen then
      ST.toneGen = ToneGenerator(AudioManager.STREAM_MUSIC, 55)
    end
    local m = {
      tap      = { ToneGenerator.TONE_PROP_BEEP, 22 },
      ok       = { ToneGenerator.TONE_PROP_ACK, 90 },
      welcome1 = { ToneGenerator.TONE_PROP_PROMPT, 110 },
      welcome2 = { ToneGenerator.TONE_PROP_ACK, 130 },
      error    = { ToneGenerator.TONE_PROP_NACK, 140 }
    }
    local t = m[kind]
    if t then ST.toneGen.startTone(t[1], t[2]) end
  end)
end

-- Two rising notes, once, when the app opens.
function AUDIO.welcome()
  AUDIO.playSound("welcome1")
  UI.later(200, function() AUDIO.playSound("welcome2") end)
end

function UI.now()
  local t = 0
  pcall(function()
    local v = luajava.bindClass("java.lang.System").currentTimeMillis()
    local n = tonumber(v)
    if n then t = n end
  end)
  if type(t) ~= "number" then t = 0 end
  return t
end

-- One way to attach a click handler, so no screen uses the
-- view.onClick field assignment. A click that arrives while the
-- screen is still being built is ignored and printed, because a
-- handler must never run before the user has seen the button.
function UI.onClick(view, fn, label)
  if not view then return end
  local born = UI.now()
  pcall(function()
    view.setOnClickListener(luajava.createProxy("android.view.View$OnClickListener", {
      onClick = function(v)
        local now = UI.now()
        if born > 0 and now > 0 and (now - born) < 600 then
          APP.log("ignored an early click on " .. tostring(label or "a button"))
          return
        end
        if UI.closed() then return end
        AUDIO.playSound("tap")
        pcall(fn, v)
      end
    }))
  end)
end

function UI.plainText(text, sizeSp, bold)
  local tv = TextView(APP.ctx)
  tv.setText(tostring(text))
  pcall(function()
    tv.setTextSize(sizeSp or 15)
    if bold then tv.setTypeface(Typeface.DEFAULT_BOLD) end
    tv.setPadding(0, UI.dp(4), 0, UI.dp(4))
    tv.setFocusable(true)
  end)
  return tv
end

function UI.listButton(index, title, sub, onClick)
  local b = Button(APP.ctx)
  b.setText(tostring(title))
  pcall(function()
    b.setTextSize(16)
    b.setAllCaps(false)
    b.setGravity(3)
    b.setPadding(UI.dp(14), UI.dp(12), UI.dp(14), UI.dp(12))
  end)
  UI.setDesc(b, tostring(index) .. ". " .. tostring(title) .. ". " .. tostring(sub or ""))
  UI.onClick(b, onClick, tostring(title))
  return b
end

function UI.bigButton(text, descText, onClick)
  local b = Button(APP.ctx)
  b.setText(tostring(text))
  pcall(function()
    b.setTextSize(18)
    b.setAllCaps(false)
    b.setPadding(UI.dp(16), UI.dp(16), UI.dp(16), UI.dp(16))
    b.setMinHeight(UI.dp(58))
  end)
  UI.setDesc(b, descText or text)
  UI.onClick(b, onClick, tostring(text))
  return b
end

function UI.smallButton(text, descText, onClick)
  local b = Button(APP.ctx)
  b.setText(tostring(text))
  pcall(function()
    b.setTextSize(15)
    b.setAllCaps(false)
    b.setPadding(UI.dp(10), UI.dp(12), UI.dp(10), UI.dp(12))
  end)
  UI.setDesc(b, descText or text)
  UI.onClick(b, onClick, tostring(text))
  return b
end

-- ============================================================
-- 6. DIALOG MANAGER  (his app never calls setContentView; every
--    screen is a LuaDialog, so this app does the same)
-- ============================================================
-- The soft input constant is looked up defensively: if the class
-- is missing, the dialog still opens.
function UI.softMode()
  local v = nil
  pcall(function() v = WindowManager.LayoutParams.SOFT_INPUT_STATE_HIDDEN end)
  return v
end

function UI.registerSubDialog(dlg)
  if dlg then ST.activeSubDialogs[dlg] = true end
end

function UI.closeSubDialog(dlg)
  if dlg then
    ST.activeSubDialogs[dlg] = nil
    pcall(function() dlg.dismiss() end)
  end
end

-- Every screen fills the whole window. A dialog sizes itself to
-- its content unless the window is told otherwise, and the window
-- only exists after show(), so this is applied before and after
-- showing, and once more a moment later.
function UI.styleFullscreenDialog(dlg, softMode)
  if not dlg then return end
  pcall(function() dlg.setCanceledOnTouchOutside(false) end)
  local w = nil
  pcall(function() w = dlg.getWindow() end)
  if not w then return end

  -- Match the parent in both directions, through the window.
  pcall(function()
    w.setLayout(WindowManager.LayoutParams.MATCH_PARENT, WindowManager.LayoutParams.MATCH_PARENT)
  end)
  pcall(function()
    local lp = w.getAttributes()
    if lp then
      lp.width = WindowManager.LayoutParams.MATCH_PARENT
      lp.height = WindowManager.LayoutParams.MATCH_PARENT
      lp.dimAmount = 0.0
      w.setAttributes(lp)
    end
  end)

  -- No frame, no border, no dim behind it.
  pcall(function() w.clearFlags(WindowManager.LayoutParams.FLAG_DIM_BEHIND) end)
  local seeThrough = false
  pcall(function() w.setBackgroundDrawable(ColorDrawable(0)); seeThrough = true end)
  if not seeThrough then
    pcall(function() w.setBackgroundDrawableResource(android.R.color.transparent) end)
  end

  -- Full screen, the way a player behaves: no status bar and no
  -- navigation bar, and they come back when he leaves.
  pcall(function() w.addFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN) end)
  pcall(function() w.addFlags(WindowManager.LayoutParams.FLAG_LAYOUT_IN_SCREEN) end)
  pcall(function()
    local dv = w.getDecorView()
    if not dv then return end
    local f = 0
    pcall(function() f = f + View.SYSTEM_UI_FLAG_FULLSCREEN end)
    pcall(function() f = f + View.SYSTEM_UI_FLAG_HIDE_NAVIGATION end)
    pcall(function() f = f + View.SYSTEM_UI_FLAG_LAYOUT_STABLE end)
    pcall(function() f = f + View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN end)
    pcall(function() f = f + View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION end)
    pcall(function() f = f + View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY end)
    dv.setSystemUiVisibility(f)
  end)

  if softMode then pcall(function() w.setSoftInputMode(softMode) end) end
end

function UI.closeAllDialogs()
  local list = {}
  for d in pairs(ST.activeSubDialogs) do table.insert(list, d) end
  if #list > 0 then APP.log("closing " .. tostring(#list) .. " open dialog") end
  for _, d in ipairs(list) do
    pcall(function() d.dismiss() end)
  end
  ST.activeSubDialogs = {}
  ST.curDlg = nil
end

-- Open a screen. Uses LuaDialog like his app, and falls back to
-- setContentView if the dialog class is not there. This is the
-- only place in the app that opens a dialog, apart from the Exit
-- confirmation.
function UI.openScreen(view, spokenTitle, spokenHint)
  -- Exit is one way. After he confirms, no screen can be opened
  -- again by anything, scheduled or not.
  if UI.closed() then
    APP.log("openScreen ignored: the app is closing")
    return false
  end
  local label = tostring(spokenTitle or ST.screen or "screen")
  if not view then
    APP.log("openScreen: no view for " .. label .. ", nothing opened")
    if spokenTitle then UI.announceScreen(spokenTitle, spokenHint) end
    return false
  end

  APP.log("opening: " .. label)
  local opened = false
  local d = nil
  if LuaDialog then
    opened = pcall(function()
      ST.suppressCancel = true
      pcall(UI.closeAllDialogs)
      ST.suppressCancel = false
      d = LuaDialog(APP.ctx)
      -- No title bar over the screen.
      pcall(function() d.requestWindowFeature(Window.FEATURE_NO_TITLE) end)
      d.setView(view)
      UI.styleFullscreenDialog(d, UI.softMode())
      -- Back is handled here, one level at a time, so the dialog
      -- itself never closes on a back press.
      pcall(function()
        d.setOnKeyListener(luajava.createProxy("android.content.DialogInterface$OnKeyListener", {
          onKey = function(dlg, keyCode, event)
            local kc = 0
            pcall(function() kc = tonumber(keyCode) end)
            if kc ~= 4 then return false end
            local act = 0
            pcall(function() act = tonumber(event.getAction()) end)
            if act == 0 then pcall(SCR.goBack) end
            return true
          end
        }))
      end)
      -- If this build does not hand keys to a dialog, the cancel
      -- listener is the fallback and goes back the same way.
      d.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
        onCancel = function()
          ST.activeSubDialogs[d] = nil
          if ST.curDlg == d then ST.curDlg = nil end
          if ST.suppressCancel then return end
          pcall(SCR.goBack)
        end
      }))
      d.show()
      -- The window exists only now, so the size is set again.
      UI.styleFullscreenDialog(d, UI.softMode())
      UI.later(160, function() pcall(function() UI.styleFullscreenDialog(d, UI.softMode()) end) end)
    end)
    if opened then
      UI.registerSubDialog(d)
      ST.curDlg = d
      APP.log("dialog opened: " .. label)
    else
      APP.log("dialog could not be opened for " .. label)
      pcall(function() if d then d.dismiss() end end)
      d = nil
    end
  end

  if not opened then
    pcall(function()
      if activity and activity.setContentView then
        activity.setContentView(view)
        APP.log("screen shown with setContentView: " .. label)
      end
    end)
  end

  if spokenTitle then UI.announceScreen(spokenTitle, spokenHint) end
  return opened
end

-- A scrollable column with a heading, used by every screen.
function UI.frame(titleText)
  local ids = {}
  local root = UI.loadAccessible({
    ScrollView, layout_width = "fill", layout_height = "fill", backgroundColor = "#F1F5F9",
    { LinearLayout, id = "ll_body", orientation = "vertical",
      layout_width = "fill", padding = "16dp",
      { TextView, id = "tv_title", text = tostring(titleText),
        textSize = UI.spSize(24), textColor = "#0F172A", padding = "6dp", focusable = true }
    }
  }, ids)
  UI.makeHeading(ids.tv_title)
  UI.setDesc(ids.tv_title, tostring(titleText) .. ", heading")
  return root, ids.ll_body, ids
end

function UI.clearList(container)
  if not container then return end
  pcall(function() container.removeAllViews() end)
end
-- ============================================================
-- 7. NETWORK
-- ============================================================
-- Two rules here, learned from his runtime:
--   1. A GET goes through AndroLua+'s own Http.get, which runs in
--      the main Lua state. That is the path his own app uses.
--   2. A function handed to task() runs in a SEPARATE Lua state
--      where none of this app's globals exist. So every such
--      function is written self contained: it imports what it
--      needs inside itself, uses only its arguments, and touches
--      no global at all. The callback that comes back runs in the
--      main state again, so it may use globals freely.

function NET.urlEncode(s)
  local ok, r = pcall(function() return tostring(URLEncoder.encode(tostring(s or ""), "UTF-8")) end)
  if ok then return r end
  return tostring(s or "")
end

-- Runs in a separate Lua state. No globals. Returns four values.
local function rawGetWorker(u, ua)
  require "import"
  import "java.net.URL"
  import "java.io.BufferedReader"
  import "java.io.InputStreamReader"
  import "java.lang.StringBuilder"

  local ok, body, code = pcall(function()
    local c = URL(tostring(u)).openConnection()
    c.setInstanceFollowRedirects(true)
    c.setRequestProperty("User-Agent", tostring(ua))
    c.setRequestProperty("Accept", "application/json, text/plain, */*")
    c.setConnectTimeout(10000)
    c.setReadTimeout(20000)
    local cd = tonumber(c.getResponseCode()) or 0
    local bd = ""
    local function readAll(is)
      local br = BufferedReader(InputStreamReader(is, "UTF-8"))
      local sb = StringBuilder()
      local line = br.readLine()
      while line ~= nil do
        sb.append(line)
        line = br.readLine()
      end
      br.close()
      return tostring(sb.toString())
    end
    if cd >= 200 and cd < 300 then
      bd = readAll(c.getInputStream())
    else
      pcall(function() bd = readAll(c.getErrorStream()) end)
    end
    pcall(function() c.disconnect() end)
    return bd, cd
  end)

  if not ok then return false, "", 0, tostring(body) end
  local cd = tonumber(code) or 0
  return (cd >= 200 and cd < 300), tostring(body or ""), cd, nil
end

-- Runs in a separate Lua state. No globals. Returns four values.
local function postWorker(u, bodyText, ua)
  require "import"
  import "java.net.URL"
  import "java.io.BufferedReader"
  import "java.io.InputStreamReader"
  import "java.io.OutputStream"
  import "java.lang.String"
  import "java.lang.StringBuilder"

  local ok, resp, code = pcall(function()
    local c = URL(tostring(u)).openConnection()
    c.setRequestMethod("POST")
    c.setDoOutput(true)
    c.setConnectTimeout(10000)
    c.setReadTimeout(45000)
    c.setRequestProperty("Content-Type", "application/json; charset=utf-8")
    c.setRequestProperty("Accept", "application/json")
    c.setRequestProperty("User-Agent", tostring(ua))
    local bytes = String(tostring(bodyText)).getBytes("UTF-8")
    local os = c.getOutputStream()
    os.write(bytes)
    os.flush()
    os.close()
    local cd = tonumber(c.getResponseCode()) or 0
    local bd = ""
    local function readAll(is)
      local br = BufferedReader(InputStreamReader(is, "UTF-8"))
      local sb = StringBuilder()
      local line = br.readLine()
      while line ~= nil do
        sb.append(line)
        line = br.readLine()
      end
      br.close()
      return tostring(sb.toString())
    end
    if cd >= 200 and cd < 300 then
      bd = readAll(c.getInputStream())
    else
      pcall(function() bd = readAll(c.getErrorStream()) end)
    end
    pcall(function() c.disconnect() end)
    return bd, cd
  end)

  if not ok then return false, "", 0, tostring(resp) end
  local cd = tonumber(code) or 0
  return (cd >= 200 and cd < 300), tostring(resp or ""), cd, nil
end

-- Plain GET in a background state, delivered on the main state.
function NET.rawGetAsync(url, onResult)
  local ua = tostring(APP.UA)
  local done = function(ok, body, code, err)
    if onResult then pcall(onResult, ok, body, code, err) end
  end
  if task then
    local started = pcall(function()
      task(rawGetWorker, tostring(url), ua, done)
    end)
    if started then return end
  end
  -- No task available at all: do it here. Only reached on a build
  -- without task(), which his phone does not have.
  local a, b, c, d = rawGetWorker(tostring(url), ua)
  done(a, b, c, d)
end

-- GET that uses Http.get first, the way his app does.
function NET.getAsync(urlStr, onResult)
  local url = tostring(urlStr or "")
  local delivered = false
  local function finish(ok, body, code, err)
    if delivered then return end
    delivered = true
    if onResult then pcall(onResult, ok, body, code, err) end
  end

  if Http and Http.get then
    local registered = pcall(function()
      Http.get(url, nil, "UTF-8", nil, function(code, content)
        local c = tonumber(code) or 0
        if c == 200 and content and tostring(content) ~= "" then
          finish(true, tostring(content), c, nil)
        else
          APP.log("Http.get answered " .. tostring(code) .. " for " .. url)
          NET.rawGetAsync(url, finish)
        end
      end)
    end)
    if registered then return end
    APP.log("Http.get could not be used, trying HttpURLConnection for " .. url)
  end

  NET.rawGetAsync(url, finish)
end

-- POST of a JSON body, through the background worker above.
function NET.postJsonAsync(url, bodyText, onResult)
  local ua = tostring(APP.UA)
  local done = function(s, resp, code, err)
    if onResult then pcall(onResult, s, resp, code, err) end
  end
  if task then
    local started = pcall(function()
      task(postWorker, tostring(url), tostring(bodyText), ua, done)
    end)
    if started then return end
  end
  local a, b, c, d = postWorker(tostring(url), tostring(bodyText), ua)
  done(a, b, c, d)
end

-- JSON helpers that never throw.
function NET.jObj(text)
  local ok, o = pcall(function() return JSONObject(tostring(text)) end)
  if ok then return o end
  return nil
end

function NET.jStr(obj, key, fallback)
  if not obj then return fallback or "" end
  local ok, v = pcall(function() return tostring(obj.optString(tostring(key), tostring(fallback or ""))) end)
  if ok and v and v ~= "null" then return v end
  return fallback or ""
end

function NET.jNum(obj, key, fallback)
  if not obj then return fallback or 0 end
  local ok, v = pcall(function() return tonumber(obj.optDouble(tostring(key), tonumber(fallback) or 0)) end)
  if ok and v then return v end
  return fallback or 0
end

-- A POST with one extra header, for services that take the key in
-- a header instead of the address.
local function postWorkerAuth(u, bodyText, ua, hName, hValue)
  require "import"
  import "java.net.URL"
  import "java.io.BufferedReader"
  import "java.io.InputStreamReader"
  import "java.io.OutputStream"
  import "java.lang.String"
  import "java.lang.StringBuilder"

  local ok, resp, code = pcall(function()
    local c = URL(tostring(u)).openConnection()
    c.setRequestMethod("POST")
    c.setDoOutput(true)
    c.setConnectTimeout(10000)
    c.setReadTimeout(45000)
    c.setRequestProperty("Content-Type", "application/json; charset=utf-8")
    c.setRequestProperty("Accept", "application/json")
    c.setRequestProperty("User-Agent", tostring(ua))
    if tostring(hName) ~= "" then
      c.setRequestProperty(tostring(hName), tostring(hValue))
    end
    local bytes = String(tostring(bodyText)).getBytes("UTF-8")
    local os = c.getOutputStream()
    os.write(bytes)
    os.flush()
    os.close()
    local cd = tonumber(c.getResponseCode()) or 0
    local bd = ""
    local function readAll(is)
      local br = BufferedReader(InputStreamReader(is, "UTF-8"))
      local sb = StringBuilder()
      local line = br.readLine()
      while line ~= nil do
        sb.append(line)
        line = br.readLine()
      end
      br.close()
      return tostring(sb.toString())
    end
    if cd >= 200 and cd < 300 then
      bd = readAll(c.getInputStream())
    else
      pcall(function() bd = readAll(c.getErrorStream()) end)
    end
    pcall(function() c.disconnect() end)
    return bd, cd
  end)

  if not ok then return false, "", 0, tostring(resp) end
  local cd = tonumber(code) or 0
  return (cd >= 200 and cd < 300), tostring(resp or ""), cd, nil
end

-- A GET with one extra header.
local function getWorkerAuth(u, ua, hName, hValue)
  require "import"
  import "java.net.URL"
  import "java.io.BufferedReader"
  import "java.io.InputStreamReader"
  import "java.lang.StringBuilder"

  local ok, body, code = pcall(function()
    local c = URL(tostring(u)).openConnection()
    c.setInstanceFollowRedirects(true)
    c.setRequestProperty("User-Agent", tostring(ua))
    c.setRequestProperty("Accept", "application/json, text/plain, */*")
    if tostring(hName) ~= "" then
      c.setRequestProperty(tostring(hName), tostring(hValue))
    end
    c.setConnectTimeout(10000)
    c.setReadTimeout(20000)
    local cd = tonumber(c.getResponseCode()) or 0
    local bd = ""
    local function readAll(is)
      local br = BufferedReader(InputStreamReader(is, "UTF-8"))
      local sb = StringBuilder()
      local line = br.readLine()
      while line ~= nil do
        sb.append(line)
        line = br.readLine()
      end
      br.close()
      return tostring(sb.toString())
    end
    if cd >= 200 and cd < 300 then
      bd = readAll(c.getInputStream())
    else
      pcall(function() bd = readAll(c.getErrorStream()) end)
    end
    pcall(function() c.disconnect() end)
    return bd, cd
  end)

  if not ok then return false, "", 0, tostring(body) end
  local cd = tonumber(code) or 0
  return (cd >= 200 and cd < 300), tostring(body or ""), cd, nil
end

function NET.postJsonAuthAsync(url, bodyText, headerName, headerValue, onResult)
  local ua = tostring(APP.UA)
  local done = function(ok, resp, code, err)
    if onResult then pcall(onResult, ok, resp, code, err) end
  end
  if task then
    local started = pcall(function()
      task(postWorkerAuth, tostring(url), tostring(bodyText), ua,
        tostring(headerName or ""), tostring(headerValue or ""), done)
    end)
    if started then return end
  end
  local a, b, c, d = postWorkerAuth(tostring(url), tostring(bodyText), ua,
    tostring(headerName or ""), tostring(headerValue or ""))
  done(a, b, c, d)
end

function NET.getHeaderAsync(url, headerName, headerValue, onResult)
  local ua = tostring(APP.UA)
  local done = function(ok, body, code, err)
    if onResult then pcall(onResult, ok, body, code, err) end
  end
  if task then
    local started = pcall(function()
      task(getWorkerAuth, tostring(url), ua,
        tostring(headerName or ""), tostring(headerValue or ""), done)
    end)
    if started then return end
  end
  local a, b, c, d = getWorkerAuth(tostring(url), ua,
    tostring(headerName or ""), tostring(headerValue or ""))
  done(a, b, c, d)
end
-- ============================================================
-- 8. ONLINE MUSIC SEARCH
-- ============================================================
-- Providers, tried in this order and stopped at the first one
-- that returns something:
--   1. JioSaavn  - the actual song, full length, up to 320 kbps
--   2. JioSaavn mirror (same API, second host)
--   3. Audius    - full length, but user uploads
--   4. iTunes    - 30 second preview, labelled
--   5. Deezer    - 30 second preview, labelled
--
-- JioSaavn checked on 1 January 2027: search returns the real
-- track with five quality tiers, and the 320 kbps file is AAC in
-- an mp4 container, 10.7 MB for a 4 minute 28 second song.

MUS.SAAVN_BASES = {
  "https://saavn.sumit.co/api",
  "https://saavnx.vercel.app/api"
}
MUS.SAAVN_HOSTS = {
  MUS.SAAVN_BASES[1] .. "/search/songs",
  MUS.SAAVN_BASES[2] .. "/search/songs"
}
-- JioSaavn's "Trending Today" playlist. Checked on 1 January 2027:
-- twenty songs, each with the five quality tiers. If it ever stops
-- working, the app falls back to a search, so nothing breaks.
MUS.TRENDING_PLAYLIST = "110858205"
MUS.AUDIUS_BASE = "https://api.audius.co"
MUS.APP_NAME    = "OHQMPC"

function MUS.clean(s)
  local t = tostring(s or "")
  t = t:gsub("&quot;", '"'):gsub("&#039;", "'"):gsub("&#39;", "'")
  t = t:gsub("&amp;", "&"):gsub("&lt;", "<"):gsub("&gt;", ">")
  t = t:gsub("<[^>]+>", "")
  t = t:gsub("^%s+", ""):gsub("%s+$", "")
  return t
end

function MUS.saavnUrl(host, query, limit)
  return host .. "?query=" .. NET.urlEncode(query) .. "&limit=" .. tostring(limit or 20)
end

function MUS.audiusUrl(query)
  return MUS.AUDIUS_BASE .. "/v1/tracks/search?query=" .. NET.urlEncode(query)
    .. "&app_name=" .. MUS.APP_NAME .. "&limit=25"
end

function MUS.itunesUrl(query)
  return "https://itunes.apple.com/search?term=" .. NET.urlEncode(query)
    .. "&media=music&entity=song&limit=10"
end

function MUS.deezerUrl(query)
  return "https://api.deezer.com/search?q=" .. NET.urlEncode(query) .. "&limit=10"
end

-- JioSaavn: the real song, full length, best quality tier.
function MUS.parseSaavn(body)
  local list = {}
  pcall(function()
    local root = NET.jObj(body)
    if not root then return end
    local data = nil
    pcall(function() data = root.optJSONObject("data") end)
    local arr = nil
    pcall(function() if data then arr = data.optJSONArray("results") end end)
    if not arr then
      -- A playlist and an artist's song list put the same songs
      -- under "songs" instead of "results".
      pcall(function() if data then arr = data.optJSONArray("songs") end end)
    end
    if not arr then return end

    for i = 0, arr.length() - 1 do
      local it = nil
      pcall(function() it = arr.optJSONObject(i) end)
      if it then
        local name = tostring(it.optString("name", ""))
        local dur = tonumber(it.optInt("duration", 0)) or 0

        -- Highest quality tier that exists for this song.
        local bestUrl, bestKbps = "", 0
        local dls = nil
        pcall(function() dls = it.optJSONArray("downloadUrl") end)
        if dls then
          for j = 0, dls.length() - 1 do
            local e = nil
            pcall(function() e = dls.optJSONObject(j) end)
            if e then
              local u = tostring(e.optString("url", ""))
              local qs = tostring(e.optString("quality", ""))
              local kbps = tonumber(qs:match("(%d+)")) or 0
              if u ~= "" and kbps > bestKbps then
                bestKbps = kbps
                bestUrl = u
              end
            end
          end
        end

        local art = ""
        local imgs = nil
        pcall(function() imgs = it.optJSONArray("image") end)
        if imgs and imgs.length() > 0 then
          local e = nil
          pcall(function() e = imgs.optJSONObject(imgs.length() - 1) end)
          if e then art = tostring(e.optString("url", "")) end
        end

        local artist = ""
        pcall(function()
          local pa = it.optJSONObject("artists")
          local pr = pa and pa.optJSONArray("primary")
          if pr and pr.length() > 0 then
            local a0 = pr.optJSONObject(0)
            if a0 then artist = tostring(a0.optString("name", "")) end
          end
        end)

        if name ~= "" and bestUrl ~= "" then
          table.insert(list, {
            title   = MUS.clean(name),
            artist  = MUS.clean(artist),
            art     = art,
            durMs   = dur * 1000,
            url     = bestUrl,
            source  = "JioSaavn",
            quality = tostring(bestKbps) .. " kbps",
            full    = true
          })
        end
      end
    end
  end)
  return list
end

function MUS.parseAudius(body)
  local list = {}
  pcall(function()
    local root = NET.jObj(body)
    local arr = nil
    pcall(function() arr = root.optJSONArray("data") end)
    if not arr then return end
    for i = 0, arr.length() - 1 do
      local it = nil
      pcall(function() it = arr.optJSONObject(i) end)
      if it then
        local streamable = true
        pcall(function() streamable = it.optBoolean("is_streamable", true) end)
        local tid = NET.jStr(it, "id", "")
        if streamable and tid ~= "" then
          local art = ""
          pcall(function()
            local a = it.optJSONObject("artwork")
            if a then art = tostring(a.optString("480x480", "")) end
          end)
          local artist = ""
          pcall(function()
            local u = it.optJSONObject("user")
            if u then artist = tostring(u.optString("name", "")) end
          end)
          table.insert(list, {
            title  = MUS.clean(NET.jStr(it, "title", "Song")),
            artist = MUS.clean(artist),
            art    = art,
            durMs  = math.floor(NET.jNum(it, "duration", 0) * 1000),
            url    = MUS.AUDIUS_BASE .. "/v1/tracks/" .. tid .. "/stream?app_name=" .. MUS.APP_NAME,
            source = "Audius",
            full   = true
          })
        end
      end
    end
  end)
  return list
end

function MUS.parseItunes(body)
  local list = {}
  pcall(function()
    local root = NET.jObj(body)
    local arr = nil
    pcall(function() arr = root.optJSONArray("results") end)
    if not arr then return end
    for i = 0, arr.length() - 1 do
      local it = nil
      pcall(function() it = arr.optJSONObject(i) end)
      if it then
        local u = NET.jStr(it, "previewUrl", "")
        if u ~= "" then
          table.insert(list, {
            title  = MUS.clean(NET.jStr(it, "trackName", "Song")),
            artist = MUS.clean(NET.jStr(it, "artistName", "")),
            art    = NET.jStr(it, "artworkUrl100", ""),
            durMs  = math.floor(NET.jNum(it, "trackTimeMillis", 30000)),
            url    = u,
            source = "iTunes preview",
            full   = false
          })
        end
      end
    end
  end)
  return list
end

function MUS.parseDeezer(body)
  local list = {}
  pcall(function()
    local root = NET.jObj(body)
    local arr = nil
    pcall(function() arr = root.optJSONArray("data") end)
    if not arr then return end
    for i = 0, arr.length() - 1 do
      local it = nil
      pcall(function() it = arr.optJSONObject(i) end)
      if it then
        local u = NET.jStr(it, "preview", "")
        if u ~= "" then
          local artist, art = "", ""
          pcall(function()
            local a = it.optJSONObject("artist")
            if a then artist = tostring(a.optString("name", "")) end
          end)
          pcall(function()
            local al = it.optJSONObject("album")
            if al then art = tostring(al.optString("cover_medium", "")) end
          end)
          table.insert(list, {
            title  = MUS.clean(NET.jStr(it, "title", "Song")),
            artist = MUS.clean(artist),
            art    = art,
            durMs  = math.floor(NET.jNum(it, "duration", 30) * 1000),
            url    = u,
            source = "Deezer preview",
            full   = false
          })
        end
      end
    end
  end)
  return list
end

-- Search everything. onDone(list, spokenSummary)
function MUS.search(query, onDone)
  local q = tostring(query or ""):gsub("^%s+", ""):gsub("%s+$", "")
  if q == "" then
    onDone({}, "Type a song name first.")
    return
  end
  CFG.lastQuery = q
  CFG.save()

  local steps = {
    { name = "JioSaavn",        url = MUS.saavnUrl(MUS.SAAVN_HOSTS[1], q, 20), parse = MUS.parseSaavn },
    { name = "JioSaavn mirror", url = MUS.saavnUrl(MUS.SAAVN_HOSTS[2], q, 20), parse = MUS.parseSaavn },
    { name = "Audius",          url = MUS.audiusUrl(q),                        parse = MUS.parseAudius },
    { name = "iTunes",          url = MUS.itunesUrl(q),                        parse = MUS.parseItunes },
    { name = "Deezer",          url = MUS.deezerUrl(q),                        parse = MUS.parseDeezer }
  }

  local finished = false
  local lastCode, lastErr = 0, ""
  local anyOk = false

  -- Safety net: never wait for ever in silence.
  UI.later(30000, function()
    if finished then return end
    finished = true
    APP.log("search timed out for " .. q)
    onDone({}, "The music services are not answering. Check the internet connection and try again.")
  end)

  local function run(i)
    if finished then return end
    if i > #steps then
      finished = true
      APP.log("search found nothing for " .. q .. " (anyOk=" .. tostring(anyOk)
        .. ", last code=" .. tostring(lastCode) .. ")")
      if anyOk then
        onDone({}, "No songs found for " .. q .. ". Try different words.")
      else
        local why = ""
        if lastCode and lastCode ~= 0 then why = " Last error code " .. tostring(lastCode) .. "." end
        onDone({}, "Could not reach the music services." .. why
          .. " Check the internet connection and try again.")
      end
      return
    end

    local st = steps[i]
    NET.getAsync(st.url, function(ok, body, code, err)
      if finished then return end
      if ok then
        anyOk = true
        local list = st.parse(body)
        if #list > 0 then
          finished = true
          APP.log("provider " .. st.name .. " returned " .. tostring(#list) .. " results for " .. q)
          local msg
          if list[1].full then
            msg = tostring(#list) .. " full songs for " .. q .. "."
            if list[1].quality then
              msg = tostring(#list) .. " full songs for " .. q .. ", " .. tostring(list[1].quality) .. "."
            end
          else
            msg = tostring(#list) .. " results for " .. q
              .. ". No full songs found, these are 30 second previews."
          end
          onDone(list, msg)
          return
        end
        APP.log("provider " .. st.name .. " returned no usable results")
      else
        lastCode, lastErr = code, err
        APP.log("provider " .. st.name .. " failed: code=" .. tostring(code) .. " err=" .. tostring(err))
      end
      run(i + 1)
    end)
  end

  run(1)
end

-- ============================================================
-- 8b. TRENDING SONGS AND ARTIST SONGS
-- ============================================================
-- Both use the same JioSaavn hosts and the same parser as the
-- search, so a song from here behaves exactly like a song from a
-- search: full length, best quality tier, and Next and Previous
-- walk the list it came from.

function MUS.trending(onDone)
  local finished = false
  local function done(list, msg)
    if finished then return end
    finished = true
    onDone(list or {}, msg or "")
  end
  UI.later(25000, function()
    done({}, "The music service is not answering.")
  end)
  local i = 0
  local function step()
    if finished then return end
    i = i + 1
    if i > #MUS.SAAVN_BASES then
      -- Last resort: a plain search, so the screen is never empty.
      MUS.search("arijit singh", function(list, msg) done(list, msg) end)
      return
    end
    local url = MUS.SAAVN_BASES[i] .. "/playlists?id=" .. MUS.TRENDING_PLAYLIST .. "&limit=20"
    NET.getAsync(url, function(ok, body, code, err)
      if finished then return end
      if ok then
        local list = MUS.parseSaavn(body)
        if #list > 0 then
          APP.log("trending playlist returned " .. tostring(#list) .. " songs")
          done(list, tostring(#list) .. " songs")
          return
        end
      end
      APP.log("trending playlist failed on host " .. tostring(i))
      step()
    end)
  end
  step()
end

function MUS.artistSongs(id, name, onDone)
  local finished = false
  local who = tostring(name or "this artist")
  local function done(list, msg)
    if finished then return end
    finished = true
    onDone(list or {}, msg or "")
  end
  UI.later(25000, function()
    done({}, "The music service is not answering.")
  end)
  local fallback = function()
    MUS.search(who, function(list, msg) done(list, msg) end)
  end
  if tostring(id or "") == "" then
    fallback()
    return
  end
  local i = 0
  local function step()
    if finished then return end
    i = i + 1
    if i > #MUS.SAAVN_BASES then
      fallback()
      return
    end
    local url = MUS.SAAVN_BASES[i] .. "/artists/" .. tostring(id) .. "/songs?limit=20"
    NET.getAsync(url, function(ok, body, code, err)
      if finished then return end
      if ok then
        local list = MUS.parseSaavn(body)
        if #list > 0 then
          APP.log("artist " .. who .. " returned " .. tostring(#list) .. " songs")
          done(list, tostring(#list) .. " songs by " .. who)
          return
        end
      end
      APP.log("artist songs failed for " .. who .. " on host " .. tostring(i))
      step()
    end)
  end
  step()
end
-- ============================================================
-- 9. PLAYBACK ENGINE
-- ============================================================
ST.mp        = nil
ST.isPlaying = false
ST.prepared  = false
ST.duration  = 0
ST.cur       = nil
ST.queue     = {}
ST.qIndex    = 0
ST.mode      = "audio"     -- "audio" or "video"
ST.speed     = 1.0
ST.eq        = nil
ST.bass      = nil
ST.virt      = nil
ST.reverb    = nil
ST.loud      = nil
ST.ticking   = false
ST.useBroadcast = false
ST.NOTIF_ID  = 8801
ST.CHANNEL   = "ohqmpc_playback"

local function audioManager()
  local am = nil
  pcall(function() am = APP.ctx.getSystemService(Context.AUDIO_SERVICE) end)
  return am
end

function PLY.release()
  pcall(function()
    if ST.mp then
      pcall(function() ST.mp.stop() end)
      pcall(function() ST.mp.reset() end)
      pcall(function() ST.mp.release() end)
      ST.mp = nil
    end
  end)
  pcall(function() if ST.eq then ST.eq.release(); ST.eq = nil end end)
  pcall(function() if ST.bass then ST.bass.release(); ST.bass = nil end end)
  pcall(function() if ST.virt then ST.virt.release(); ST.virt = nil end end)
  pcall(function() if ST.reverb then ST.reverb.release(); ST.reverb = nil end end)
  pcall(function() if ST.loud then ST.loud.release(); ST.loud = nil end end)
  ST.prepared = false
  ST.isPlaying = false
end

-- Attach every sound effect we can reach on this phone.
function PLY.attachEffects()
  if not ST.mp then return end
  pcall(function()
    local sid = ST.mp.getAudioSessionId()
    ST.eq = Equalizer(0, sid)
    ST.eq.setEnabled(true)
  end)
  pcall(function()
    local sid = ST.mp.getAudioSessionId()
    ST.bass = BassBoost(0, sid)
    ST.bass.setEnabled(true)
    ST.bass.setStrength(math.max(0, math.min(1000, tonumber(CFG.bassLevel) or 0)))
  end)
  pcall(function()
    local sid = ST.mp.getAudioSessionId()
    ST.virt = Virtualizer(0, sid)
    ST.virt.setEnabled((tonumber(CFG.virtLevel) or 0) > 0)
    ST.virt.setStrength(math.max(0, math.min(1000, tonumber(CFG.virtLevel) or 0)))
  end)
  pcall(function()
    local sid = ST.mp.getAudioSessionId()
    ST.reverb = PresetReverb(0, sid)
    ST.reverb.setEnabled((tonumber(CFG.reverbPreset) or 0) > 0)
    if (tonumber(CFG.reverbPreset) or 0) > 0 then
      ST.reverb.setPreset(tonumber(CFG.reverbPreset))
    end
  end)
  pcall(function()
    if Build.VERSION.SDK_INT >= 19 then
      local sid = ST.mp.getAudioSessionId()
      ST.loud = LoudnessEnhancer(sid)
      ST.loud.setEnabled(true)
      ST.loud.setTargetGain(0)
    end
  end)
  -- Remember the saved preset and apply it.
  if (tonumber(CFG.eqPreset) or -1) >= 0 then
    pcall(function() ST.eq.usePreset(tonumber(CFG.eqPreset)) end)
  end
  -- Bass, treble and the volume boost are separate effects, so
  -- all three hold at the same time.
  PLY.applyBass()
  PLY.applyTreble()
  PLY.applyBoost()
end

-- Bass. Up to 100 percent it is the bass boost effect. Past 100
-- it also lifts the two lowest equalizer bands, so the ceiling is
-- higher than the effect alone can reach.
function PLY.applyBass()
  local level = tonumber(CFG.bassLevel) or 0
  if level < 0 then level = 0 end
  if level > 200 then level = 200 end
  local strength = math.floor(math.min(1000, level * 5))
  pcall(function()
    if ST.bass then
      ST.bass.setEnabled(level > 0)
      ST.bass.setStrength(strength)
    end
  end)
  pcall(function()
    if not ST.eq then return end
    local n = tonumber(ST.eq.getNumberOfBands())
    if not n or n < 1 then return end
    local extra = 0
    if level > 100 then extra = math.floor((level - 100) * 12) end
    pcall(function() ST.eq.setBandLevel(0, extra) end)
    if n >= 3 then
      pcall(function() ST.eq.setBandLevel(1, math.floor(extra * 0.6)) end)
    end
  end)
end

-- Treble, on the top two equalizer bands. Kept apart from the
-- bass boost so both can be raised together. The ceiling is now
-- 200 percent, which is 24 decibels.
function PLY.applyTreble()
  local level = tonumber(CFG.trebleLevel) or 0
  if level < 0 then level = 0 end
  if level > 200 then level = 200 end
  pcall(function()
    if not ST.eq then return end
    local n = tonumber(ST.eq.getNumberOfBands())
    if not n or n < 1 then return end
    local mb = math.floor(level * 12)          -- 0 to 200 percent, 0 to 24 dB
    pcall(function() ST.eq.setBandLevel(n - 1, mb) end)
    if n >= 2 then
      pcall(function() ST.eq.setBandLevel(n - 2, math.floor(mb * 0.7)) end)
    end
    if n >= 4 then
      pcall(function() ST.eq.setBandLevel(n - 3, math.floor(mb * 0.4)) end)
    end
  end)
end

-- Volume boost. 100 percent is normal, and every 50 percent step
-- adds 4 decibels, up to 300 percent. It rides on the loudness
-- enhancer, which the phone clamps to what it can do.
function PLY.applyBoost()
  local pct = tonumber(CFG.boostPercent) or 100
  if pct < 100 then pct = 100 end
  if pct > 300 then pct = 300 end
  local mb = math.floor((pct - 100) * 8)      -- 0 to 16 dB
  pcall(function()
    if ST.loud then
      ST.loud.setEnabled(true)
      ST.loud.setTargetGain(mb)
    end
  end)
end

function PLY.setSpeed(x)
  local s = tonumber(x) or 1.0
  if s < 0.25 then s = 0.25 end
  if s > 4.0 then s = 4.0 end
  ST.speed = s
  CFG.playSpeed = s
  CFG.save()
  if not ST.mp then
    UI.speak("Speed " .. string.format("%.2f", s) .. " times. It will apply to the next song.", true)
    return
  end
  local ok = pcall(function()
    if Build.VERSION.SDK_INT >= 23 then
      local PP = APP.cls("android.media.PlaybackParams")
      local pp = PP()
      pp.setSpeed(s)
      pp.setPitch(1.0)
      local wasPlaying = ST.isPlaying
      ST.mp.setPlaybackParams(pp)
      if not wasPlaying then ST.mp.pause(); ST.isPlaying = false end
    end
  end)
  if ok and Build.VERSION.SDK_INT >= 23 then
    UI.speak("Speed " .. string.format("%.2f", s) .. " times.", true)
  else
    UI.speak("Speed control is not available on this Android version.", true)
  end
end

-- ============================================================
-- THE NOTIFICATION
-- ============================================================
function PLY.registerCmdReceiver()
  pcall(function()
    local r = luajava.createProxy("android.content.BroadcastReceiver", {
      onReceive = function(ctx, intent)
        local a = ""
        pcall(function() a = tostring(intent.getAction() or "") end)
        if a == "OHQMPC_TOGGLE" then PLY.toggle()
        elseif a == "OHQMPC_NEXT" then PLY.next()
        elseif a == "OHQMPC_PREV" then PLY.prev()
        elseif a == "OHQMPC_STOP" then PLY.stop() end
      end
    })
    local IF = APP.cls("android.content.IntentFilter")
    if not IF then return end
    APP.ctx.registerReceiver(r, IF("OHQMPC_CMD"))
    ST.cmdReceiver = r
    ST.useBroadcast = true
  end)
end

local function piFlags()
  local f = 0x08000000 -- FLAG_UPDATE_CURRENT
  if Build.VERSION.SDK_INT >= 23 then f = f + 0x04000000 end -- FLAG_IMMUTABLE
  return f
end

local function actionIntent(action)
  local IntentCls = APP.cls("android.content.Intent")
  local i = IntentCls(action)
  pcall(function() i.setPackage(tostring(APP.ctx.getPackageName())) end)
  return i
end

local function makePending(action, reqCode)
  local ok, pi = pcall(function()
    local PI = APP.cls("android.app.PendingIntent")
    if ST.useBroadcast then
      return PI.getBroadcast(APP.ctx, reqCode, actionIntent(action), piFlags())
    end
    local IntentCls = APP.cls("android.content.Intent")
    local i = IntentCls(APP.ctx, APP.ctx.getClass())
    i.setAction(action)
    i.addFlags(0x20000000) -- FLAG_ACTIVITY_SINGLE_TOP
    return PI.getActivity(APP.ctx, reqCode, i, piFlags())
  end)
  if ok then return pi end
  return nil
end

function PLY.notify()
  pcall(function()
    local NM = APP.cls("android.app.NotificationManager")
    local NB = APP.cls("android.app.Notification$Builder")
    if not NM or not NB then return end
    if not ST.nm then ST.nm = APP.ctx.getSystemService(Context.NOTIFICATION_SERVICE) end
    if not ST.nm then return end

    if Build.VERSION.SDK_INT >= 26 then
      local NC = APP.cls("android.app.NotificationChannel")
      if NC then
        local ch = NC(ST.CHANNEL, "Music playback", 2)
        pcall(function() ch.setDescription("Playback controls for the music player") end)
        pcall(function() ST.nm.createNotificationChannel(ch) end)
      end
    end

    local icon = 0
    pcall(function() icon = luajava.bindClass("android.R$drawable").ic_media_play end)
    if icon == 0 then pcall(function() icon = APP.ctx.getApplicationInfo().icon end) end

    local title  = "Nothing playing"
    local artist = "Online High Quality Music Player Center"
    local state  = "Stopped"
    if ST.cur then
      title  = tostring(ST.cur.title or "Track")
      artist = tostring(ST.cur.artist or "")
      state  = ST.isPlaying and "Playing" or "Paused"
    end

    local b
    if Build.VERSION.SDK_INT >= 26 then
      b = NB(APP.ctx, ST.CHANNEL)
    else
      b = NB(APP.ctx)
    end
    b.setContentTitle(title)
    b.setContentText(artist .. (artist ~= "" and " - " or "") .. state)
    if icon ~= 0 then b.setSmallIcon(icon) end
    b.setOngoing(ST.isPlaying)
    b.setOnlyAlertOnce(true)
    b.setShowWhen(false)

    local openPi = makePending("OHQMPC_OPEN", 11)
    if openPi then b.setContentIntent(openPi) end

    local prevPi = makePending("OHQMPC_PREV", 12)
    local togPi  = makePending("OHQMPC_TOGGLE", 13)
    local nextPi = makePending("OHQMPC_NEXT", 14)
    if prevPi then b.addAction(0, "Previous", prevPi) end
    if togPi  then b.addAction(0, ST.isPlaying and "Pause" or "Play", togPi) end
    if nextPi then b.addAction(0, "Next", nextPi) end
    local stopPi = makePending("OHQMPC_STOP", 15)
    if stopPi then
      b.addAction(0, "Stop", stopPi)
      pcall(function() b.setDeleteIntent(stopPi) end)
    end

    pcall(function() ST.nm.notify(ST.NOTIF_ID, b.build()) end)
  end)
end

function PLY.cancelNotify()
  pcall(function()
    if ST.nm then ST.nm.cancel(ST.NOTIF_ID) end
  end)
end

-- The one authoritative stop. Every stop path ends here: the
-- in-app button, the notification button, a notification
-- dismissal, and the app being swiped out of Recents.
function PLY.stop(silent)
  pcall(PLY.stopTicker)
  pcall(PLY.release)
  ST.cur = nil
  ST.queue = {}
  ST.qIndex = 0
  ST.duration = 0
  ST.prepared = false
  ST.isPlaying = false
  pcall(PLY.cancelNotify)
  pcall(function()
    if ST.ids then
      if ST.ids.tv_title then ST.ids.tv_title.setText("Nothing playing") end
      if ST.ids.tv_artist then ST.ids.tv_artist.setText("") end
      if ST.ids.tv_time then ST.ids.tv_time.setText("0:00 of 0:00") end
    end
  end)
  pcall(PLY.setStatusLine)
  pcall(SCR.refreshPlayButton)
  if not silent then
    UI.speak("Stopped. Nothing is playing now.", true)
  end
end

-- Everything that has to happen when the app goes away.
function PLY.shutdown()
  ST.isShuttingDown = true
  pcall(function() if ST.ttsObj then ST.ttsObj.stop() end end)
  pcall(function() if ST.handler then ST.handler.removeCallbacksAndMessages(nil) end end)
  PLY.stop(true)
  pcall(function()
    if ST.toneGen then ST.toneGen.release(); ST.toneGen = nil end
  end)
end

-- ============================================================
-- STARTING AND CONTROLLING PLAYBACK
-- ============================================================
function PLY.setStatusLine()
  if not ST.ids or not ST.ids.tv_state then return end
  local s = "Stopped"
  if ST.prepared then
    s = ST.isPlaying and "Playing" or "Paused"
  end
  pcall(function() ST.ids.tv_state.setText(s) end)
end

function PLY.updateProgress()
  if not ST.mp or not ST.prepared then return end
  local pos, dur = 0, 0
  pcall(function() pos = ST.mp.getCurrentPosition() end)
  pcall(function() dur = ST.mp.getDuration() end)
  if dur and dur > 0 then ST.duration = dur end
  if ST.ids and ST.ids.sb_pos then
    pcall(function()
      ST.ids.sb_pos.setMax(math.max(1, ST.duration))
      ST.ids.sb_pos.setProgress(pos)
    end)
  end
  if ST.ids and ST.ids.sb_pos then
    pcall(function()
      ST.ids.sb_pos.setContentDescription("Seek bar. At " .. UI.fmtMs(pos)
        .. " of " .. UI.fmtMs(ST.duration))
    end)
  end
  if ST.ids and ST.ids.tv_time then
    pcall(function()
      ST.ids.tv_time.setText(UI.fmtClock(pos) .. " of " .. UI.fmtClock(ST.duration))
    end)
    pcall(function()
      ST.ids.tv_time.setContentDescription("Position " .. UI.fmtMs(pos) .. " of " .. UI.fmtMs(ST.duration))
    end)
  end
end

function PLY.startTicker()
  if ST.ticking then return end
  ST.ticking = true
  local step
  step = function()
    if UI.closed() or not ST.ticking then return end
    pcall(PLY.updateProgress)
    -- The same self rescheduling delay his app uses for its seek
    -- loop: task(ms, function).
    if task then
      local ok = pcall(function() task(1000, step) end)
      if not ok then ST.ticking = false end
    else
      ST.ticking = false
    end
  end
  if task then
    local ok = pcall(function() task(1000, step) end)
    if not ok then ST.ticking = false end
  else
    ST.ticking = false
  end
end

function PLY.stopTicker()
  ST.ticking = false
end

-- Load whatever is at ST.qIndex in ST.queue.
function PLY.load()
  local t = ST.queue[ST.qIndex]
  if not t then
    UI.speak("Nothing to play.", true)
    return
  end
  ST.cur = t
  PLY.release()
  PLY.setStatusLine()
  SCR.refreshPlayerTexts()

  local rawUrl = tostring(t.url or "")
  if rawUrl == "" then
    UI.error("This item has no playable link.")
    return
  end

  -- The link goes straight to MediaPlayer, which follows the
  -- redirect on its own. No background thread, so nothing here
  -- can run in a state without this app's globals.
  PLY.createPlayer(rawUrl)
end

function PLY.createPlayer(url)
  local ok = pcall(function()
    ST.mp = MediaPlayer()
    pcall(function() ST.mp.setAudioStreamType(AudioManager.STREAM_MUSIC) end)

    if ST.mode == "video" and ST.surfaceHolder then
      pcall(function() ST.mp.setDisplay(ST.surfaceHolder) end)
    end

    ST.mp.setOnPreparedListener(luajava.createProxy("android.media.MediaPlayer$OnPreparedListener", {
      onPrepared = function(mp)
        pcall(function()
          ST.prepared = true
          local d = mp.getDuration()
          ST.duration = d
          PLY.attachEffects()
          PLY.applySpeedQuiet()
          mp.start()
          ST.isPlaying = true
          PLY.afterStateChange()
          local nm = tostring(ST.cur and ST.cur.title or "track")
          local ar = tostring(ST.cur and ST.cur.artist or "")
          if ar ~= "" and ST.mode ~= "video" then nm = nm .. " by " .. ar end
          local qs = ""
          if ST.cur and ST.cur.quality then qs = ", " .. tostring(ST.cur.quality) end
          if ST.cur and ST.cur.full == false then
            UI.speak("Playing " .. nm .. ". This one is a 30 second preview.", true)
          else
            UI.speak("Playing " .. nm .. qs, true)
          end
          -- Check the player really has the whole track.
          pcall(function()
            local want = tonumber(ST.cur and ST.cur.durMs or 0) or 0
            local have = tonumber(d) or 0
            if want > 60000 and have > 0 and have < want * 0.6 then
              APP.log("duration check: player says " .. tostring(have)
                .. " ms, the track is " .. tostring(want) .. " ms")
              UI.speakQueue("The player only got " .. UI.fmtMs(have) .. " of this track.")
            end
          end)
        end)
      end
    }))

    ST.mp.setOnCompletionListener(luajava.createProxy("android.media.MediaPlayer$OnCompletionListener", {
      onCompletion = function(mp)
        pcall(function()
          ST.isPlaying = false
          PLY.notify()
          if #ST.queue > 1 then
            PLY.next()
          else
            PLY.setStatusLine()
            UI.speak("Finished.", true)
          end
        end)
      end
    }))

    ST.mp.setOnErrorListener(luajava.createProxy("android.media.MediaPlayer$OnErrorListener", {
      onError = function(mp, what, extra)
        pcall(function()
          ST.prepared = false
          ST.isPlaying = false
          PLY.setStatusLine()
          PLY.notify()
          UI.error("Could not play this track. The link may have expired. Try the next one.")
        end)
        return true
      end
    }))

    if tostring(url):sub(1, 8) == "content:" then
      ST.mp.setDataSource(APP.ctx, Uri.parse(tostring(url)))
    else
      ST.mp.setDataSource(url)
    end
    ST.mp.prepareAsync()
  end)

  if not ok then
    ST.prepared = false
    ST.isPlaying = false
    PLY.setStatusLine()
    UI.error("Could not open this link. Check the internet connection.")
  end
end

function PLY.applySpeedQuiet()
  pcall(function()
    if Build.VERSION.SDK_INT >= 23 and ST.mp and ST.speed and math.abs(ST.speed - 1.0) > 0.01 then
      local PP = APP.cls("android.media.PlaybackParams")
      local pp = PP()
      pp.setSpeed(ST.speed)
      pp.setPitch(1.0)
      ST.mp.setPlaybackParams(pp)
    end
  end)
end

function PLY.afterStateChange()
  PLY.setStatusLine()
  SCR.refreshPlayButton()
  PLY.updateProgress()
  PLY.notify()
  PLY.startTicker()
end

function PLY.play(track, queue, index, isVideo)
  if UI.closed() then return end
  ST.playerBackTo = ST.screen
  ST.mode = isVideo and "video" or "audio"
  ST.queue = queue or { track }
  ST.qIndex = index or 1
  ST.cur = ST.queue[ST.qIndex]
  SCR.showPlayer()
  PLY.load()
end

function PLY.toggle()
  if UI.closed() then return end
  if not ST.mp or not ST.prepared then
    if ST.cur then PLY.load() else UI.speak("Nothing is playing.", true) end
    return
  end
  if ST.isPlaying then
    pcall(function() ST.mp.pause() end)
    ST.isPlaying = false
    PLY.afterStateChange()
    UI.speak("Paused.", true)
  else
    pcall(function() ST.mp.start() end)
    ST.isPlaying = true
    PLY.afterStateChange()
    UI.speak("Playing.", true)
  end
end

function PLY.pause()
  if ST.mp and ST.prepared and ST.isPlaying then
    pcall(function() ST.mp.pause() end)
    ST.isPlaying = false
    PLY.afterStateChange()
    UI.speak("Paused.", true)
  end
end

function PLY.next()
  if #ST.queue == 0 then return end
  ST.qIndex = ST.qIndex + 1
  if ST.qIndex > #ST.queue then ST.qIndex = 1 end
  UI.speak("Next track.", true)
  PLY.load()
end

function PLY.prev()
  if #ST.queue == 0 then return end
  ST.qIndex = ST.qIndex - 1
  if ST.qIndex < 1 then ST.qIndex = #ST.queue end
  UI.speak("Previous track.", true)
  PLY.load()
end

function PLY.seekTo(ms)
  if not ST.mp or not ST.prepared then return end
  pcall(function()
    ST.mp.seekTo(math.floor(tonumber(ms) or 0))
    PLY.updateProgress()
  end)
end

function PLY.skip(deltaMs)
  if not ST.mp or not ST.prepared then return end
  local pos = 0
  pcall(function() pos = ST.mp.getCurrentPosition() end)
  PLY.seekTo(math.max(0, pos + deltaMs))
  UI.speak("Moved " .. UI.fmtMs(math.abs(deltaMs)) .. (deltaMs > 0 and " forward." or " back."), true)
end

function PLY.readPosition()
  if not ST.cur then
    UI.speak("Nothing is playing.", true)
    return
  end
  local pos = 0
  pcall(function() if ST.mp then pos = ST.mp.getCurrentPosition() end end)
  local state = ST.isPlaying and "Playing" or (ST.prepared and "Paused" or "Not ready")
  UI.speak(state .. ". " .. tostring(ST.cur.title or "") .. ". "
    .. UI.fmtMs(pos) .. " of " .. UI.fmtMs(ST.duration) .. ".", true)
end
-- ============================================================
-- 10. SCREENS
-- ============================================================
-- ------------------------------------------------------------
-- 10a. HOME  (three players, Settings, About. Nothing else, and
--      nothing to dismiss when it opens)
-- ------------------------------------------------------------
-- Back goes one level at a time: player to its list, list to
-- home, home to the exit question. Both the Back key and the
-- on-screen Back buttons end up here.
function SCR.goBack()
  if UI.closed() then return end
  if ST.inGoBack then return end
  ST.inGoBack = true
  local ok, err = pcall(function()
    local s = tostring(ST.screen or "home")
    if s == "player" then
      local back = tostring(ST.playerBackTo or "home")
      if back == "online" then SCR.online()
      elseif back == "offline" then SCR.offline()
      elseif back == "video" then SCR.video()
      else SCR.home() end
    elseif s == "home" then
      SCR.askExit(nil, true)
    else
      SCR.home()
    end
  end)
  ST.inGoBack = false
  if not ok then APP.log("back failed: " .. tostring(err)) end
end

-- Exit asks once, by voice, then a second press really closes.
-- The Exit button and the Back key on the home screen share it.
function SCR.askExit(bExit, fromBack)
  local now = UI.now()
  local armed = false
  if ST.exitArmed then
    if now > 0 and ST.exitArmedAt > 0 then
      armed = (now - ST.exitArmedAt) < 15000
    else
      armed = true
    end
  end
  if armed then
    ST.exitArmed = false
    ST.exitArmedAt = 0
    UI.speak("Closing the music player.", true)
    SCR.exitApp()
    return
  end
  ST.exitArmed = true
  ST.exitArmedAt = now
  if bExit then
    pcall(function() bExit.setText("Exit, press again to confirm") end)
    pcall(function() bExit.setContentDescription("Exit, press again to confirm") end)
  end
  if fromBack then
    UI.speak("Do you really want to exit the music player? Press the Back key again to confirm, or press any other button to cancel.", true)
  else
    UI.speak("Do you really want to exit the music player? Press Exit again to confirm, or press any other button to cancel.", true)
  end
  UI.later(15000, function()
    if ST.exitArmed and ST.exitArmedAt > 0 and (UI.now() - ST.exitArmedAt) >= 15000 then
      ST.exitArmed = false
      ST.exitArmedAt = 0
      if bExit then
        pcall(function() bExit.setText("Exit") end)
        pcall(function() bExit.setContentDescription("Exit. Closes the music player.") end)
      end
    end
  end)
end

function SCR.home()
  if UI.closed() then return end
  ST.screen = "home"
  local root, body, ids = UI.frame(APP.NAME)

  body.addView(UI.plainText(APP.DEV, 17, false))
  body.addView(UI.plainText(APP.VER, 16, false))

  body.addView(UI.bigButton("Video Player",
    "Video player. Plays video files stored on this phone. The player screen has a Describe button that uses Gemini to say what is happening in the video.",
    function() SCR.video() end))

  body.addView(UI.bigButton("Online Music Player",
    "Online music player. Search for any song by typing, or use Voice Search, and play it.",
    function() SCR.online() end))

  body.addView(UI.bigButton("Offline Music Player",
    "Offline music player. Plays the audio files stored on this phone.",
    function() SCR.offline() end))

  body.addView(UI.bigButton("Settings",
    "Settings. Gemini API key.", function() SCR.settings() end))

  body.addView(UI.bigButton("About",
    "About. How to use this app, and check for updates.", function() SCR.about() end))

  -- Exit asks once by voice and by button label. No dialog is
  -- opened for it, so no box can ever appear over the home screen.
  local bExit
  bExit = UI.bigButton("Exit", "Exit. Closes the music player.",
    function() SCR.askExit(bExit, false) end)
  body.addView(bExit)

  ST.ids = ids
  UI.openScreen(root, APP.NAME,
    APP.DEV .. ". " .. APP.VER
    .. ". Three players: Video Player, Online Music Player, Offline Music Player. Then Settings, then About.")
end

-- ------------------------------------------------------------
-- 10a2. EXIT
-- ------------------------------------------------------------
-- Exit is one way. The moment he confirms, ST.leaving is set and
-- every other path in the app checks it: no screen opens, no
-- timer is scheduled, no playback starts, nothing rebuilds. There
-- is no route back from here.
function SCR.exitApp()
  if ST.leaving then return end
  ST.leaving = true
  APP.log("exit: asked to leave")
  pcall(function() PLY.stop(true) end)
  pcall(PLY.cancelNotify)
  pcall(function() UI.speak("Closing the music player.", true) end)
  -- The teardown uses task directly, not UI.later, because nothing
  -- may be scheduled through the app once it is leaving.
  local started = pcall(function()
    task(1400, function() pcall(SCR.exitNow) end)
  end)
  if not started then pcall(SCR.exitNow) end
end

function SCR.exitNow()
  if ST.exited then return end
  ST.exited = true
  ST.leaving = true
  APP.log("exit: tearing down")

  -- 1. Nothing left playing, nothing left scheduled.
  pcall(PLY.shutdown)
  pcall(PLY.stopTicker)
  pcall(function() if ST.handler then ST.handler.removeCallbacksAndMessages(nil) end end)
  pcall(function() if ST.updateDlg then pcall(function() ST.updateDlg.dismiss() end); ST.updateDlg = nil end end)
  pcall(UI.closeAllDialogs)
  pcall(function() if ST.ttsObj then ST.ttsObj.stop(); ST.ttsObj.shutdown(); ST.ttsObj = nil end end)
  pcall(function() if ST.toneGen then ST.toneGen.release(); ST.toneGen = nil end end)

  -- 2. The status bar and the navigation bar go back to the system.
  pcall(function()
    if activity and activity.getWindow then
      local w = activity.getWindow()
      w.clearFlags(WindowManager.LayoutParams.FLAG_FULLSCREEN)
      local dv = w.getDecorView()
      if dv then dv.setSystemUiVisibility(0) end
    end
  end)

  -- 3. Leave. Finishing the activity is all that is needed: the
  -- phone goes back to whatever was in front before this app, so
  -- if he opened it from Telegram, he lands back in Telegram. No
  -- home intent and no moveTaskToBack, because those always jump
  -- to the launcher whatever he was doing.
  pcall(function() if activity and activity.finish then activity.finish() end end)
  pcall(function() if service and service.stopSelf then service.stopSelf() end end)
  APP.log("exit: done")

  -- Did it actually leave? Only if the answer is a demonstrable no
  -- does anything come back, so a real close can never reopen.
  local armed = pcall(function()
    task(1200, function() pcall(SCR.afterExitCheck) end)
  end)
  if not armed then pcall(SCR.afterExitCheck) end
end

-- True when this app is on its way out, or already gone.
function SCR.activityGone()
  local a = activity
  if not a then return true end
  local asked, finishing = false, false
  pcall(function()
    if a.isFinishing then
      finishing = (a.isFinishing() == true)
      asked = true
    end
  end)
  if not asked then
    pcall(function()
      if a.isDestroyed then
        finishing = (a.isDestroyed() == true)
        asked = true
      end
    end)
  end
  -- If there is no way to ask, assume it is gone. Never reopen on
  -- a guess.
  if not asked then return true end
  return finishing
end

-- The close failed: the activity is still here and is not
-- finishing, so the screen would be dead to every input. This is
-- the only path that brings the app back, and it cannot run after
-- a close that worked.
function SCR.afterExitCheck()
  if not ST.leaving then return end
  if SCR.activityGone() then
    APP.log("exit took, nothing to do")
    return
  end
  APP.log("exit did not take, coming back to the home screen")
  ST.leaving = false
  ST.exited = false
  pcall(function() AUDIO.initTtsEngine(nil, nil) end)
  pcall(SCR.home)
  UI.speak("The app could not close. You are back on the home screen.", true)
end

-- ------------------------------------------------------------
-- 10b. SETTINGS
-- ------------------------------------------------------------
function SCR.settings()
  ST.screen = "settings"
  local root, body, ids = UI.frame("Settings")

  body.addView(UI.plainText("Gemini API key", 17, true))
  body.addView(UI.plainText("Paste the key here, then press Save API key.", 15, false))

  local row = UI.loadAccessible({
    EditText, id = "ed_key", layout_width = "fill", textSize = UI.spSize(16),
    padding = "12dp", hint = "Gemini API key"
  }, ids)
  body.addView(row)
  pcall(function() ids.ed_key.setText(tostring(CFG.geminiKey or "")) end)
  pcall(function() ids.ed_key.setInputType(InputType.TYPE_CLASS_TEXT) end)
  UI.setDesc(ids.ed_key, "Gemini API key. Paste your key here, then press Save API key.")

  body.addView(UI.bigButton("Save API key", "Save API key",
    function()
      local t = ""
      pcall(function() t = tostring(ids.ed_key.getText().toString()) end)
      local before = t
      t = t:gsub("[\r\n\t]", "")
      t = t:gsub("^%s+", ""):gsub("%s+$", "")
      CFG.geminiKey = t
      CFG.save()
      if t == "" then
        UI.speak("API key cleared.", true)
        return
      end
      if before ~= t then
        APP.log("removed a line break or spaces around the Gemini key")
      end
      if t:find("%s") then
        UI.speak("The key is saved, but it has a space inside it, so it cannot work. Copy the whole key again in one piece, then press Save API key.", true)
      else
        UI.speak("API key saved.", true)
      end
    end))

  body.addView(UI.bigButton("Test Gemini key",
    "Test Gemini key. Sends one small request and says what Google answers.",
    function()
      local prob = SCR.geminiKeyProblem()
      if prob then
        UI.speak(prob, true)
        return
      end
      local key = SCR.geminiKeyClean()
      UI.speak("Testing the Gemini key. Please wait.", true)
      SCR.sendGemini(key, SCR.testBody(), function(r)
        if r and r.ok then
          UI.speak("The key works. It used " .. tostring(r.model or "a Gemini model") .. ".", true)
        else
          UI.speak((r and r.msg) or "The key could not be tested.", true)
        end
      end)
    end))

  body.addView(UI.bigButton("Get API key in Google AI Studio",
    "Get API key in Google AI Studio. Opens Google AI Studio in the browser.",
    function() SCR.openAiStudio() end))

  body.addView(UI.plainText("Description language", 17, true))
  body.addView(UI.plainText("Used by Describe on the video player. English is always spoken first, then you choose a language.", 15, false))
  local lrow = UI.loadAccessible({
    LinearLayout, id = "ll_dlang", orientation = "vertical", layout_width = "fill"
  }, ids)
  body.addView(lrow)
  for _, l in ipairs(SCR.LANGS) do
    lrow.addView(UI.smallButton("Description language: " .. l.name,
      "Description language " .. l.name,
      function()
        CFG.describeLang = l.name
        CFG.save()
        UI.speak("Description language set to " .. l.name .. ".", true)
      end))
  end

  body.addView(UI.bigButton("Sounds on or off",
    "Sounds. Turns the welcome sound and the tap sounds on or off.",
    function()
      CFG.isSoundOn = not (CFG.isSoundOn == true)
      CFG.save()
      if CFG.isSoundOn then
        AUDIO.playSound("ok")
        UI.speak("Sounds on. A short tick when you press a button, and a welcome sound when the app opens.", true)
      else
        UI.speak("Sounds off. The app will not tick or play a welcome sound.", true)
      end
    end))

  local ml = UI.plainText(SCR.geminiModelLabel(), 16, false)
  body.addView(ml)
  ids.tv_model = ml
  UI.setDesc(ml, SCR.geminiModelLabel())

  body.addView(UI.bigButton("Choose Gemini model",
    "Choose Gemini model. Reads the list of models from Google and lets you pick one.",
    function() SCR.chooseModel(ids) end))

  body.addView(UI.bigButton("Refresh Gemini models",
    "Refresh Gemini models. Checks which models answer with your key, and says which ones work.",
    function() SCR.testModels(ids) end))

  local ml2 = UI.loadAccessible({
    LinearLayout, id = "ll_models", orientation = "vertical", layout_width = "fill"
  }, ids)
  body.addView(ml2)
  ids.ll_models = ml2

  body.addView(UI.bigButton("Back to home", "Back to home", function() SCR.home() end))

  ST.ids = ids
  UI.openScreen(root, "Settings", "The Gemini API key, the description language, the model and the sounds live here.")
end

function SCR.geminiModelLabel()
  local m = tostring(CFG.geminiModel or "")
  if m == "" then
    return "Gemini model: automatic, the newest flash model Google lists."
  end
  return "Gemini model: " .. m .. "."
end

function SCR.refreshModelLabel(ids)
  pcall(function()
    if ids and ids.tv_model then
      ids.tv_model.setText(SCR.geminiModelLabel())
      ids.tv_model.setContentDescription(SCR.geminiModelLabel())
    end
  end)
end

-- Read the model list from Google and let him pick one.
function SCR.chooseModel(ids)
  local prob = SCR.geminiKeyProblem()
  if prob then
    UI.speak(prob, true)
    return
  end
  local key = SCR.geminiKeyClean()
  if ids and ids.ll_models then UI.clearList(ids.ll_models) end
  UI.speak("Reading the model list from Google. Please wait.", true)
  SCR.fetchModels(key, function(list, err)
    if not ids or not ids.ll_models then return end
    UI.clearList(ids.ll_models)
    if not list or #list == 0 then
      UI.speak(err or "The model list could not be read.", true)
      return
    end
    ids.ll_models.addView(UI.listButton(0, "Automatic",
      "Let the app choose the newest flash model. Recommended.",
      function()
        CFG.geminiModel = ""
        CFG.save()
        SCR.refreshModelLabel(ids)
        UI.clearList(ids.ll_models)
        UI.speak("Gemini model set to automatic.", true)
      end))
    for i, name in ipairs(list) do
      local pick = name
      ids.ll_models.addView(UI.listButton(i, pick, "Use " .. pick,
        function()
          CFG.geminiModel = pick
          CFG.save()
          SCR.refreshModelLabel(ids)
          UI.clearList(ids.ll_models)
          UI.speak("Gemini model set to " .. pick .. ".", true)
        end))
    end
    UI.speak(tostring(#list) .. " models. Press Automatic, or press one of them.", true)
    UI.speakQueue("The first one is " .. tostring(list[1]) .. ".")
  end)
end

function SCR.openAiStudio()
  local ok = pcall(function()
    local i = Intent(Intent.ACTION_VIEW)
    i.setData(Uri.parse(APP.AI_STUDIO_URL))
    APP.ctx.startActivity(i)
  end)
  if ok then
    UI.speak("Opening Google AI Studio.", true)
  else
    UI.error("Could not open the browser. The address is aistudio.google.com, then app, then api key.")
  end
end

-- ------------------------------------------------------------
-- 10c1. UPDATES
-- ------------------------------------------------------------
-- A newer version is newer only if its numbers are bigger, so
-- 1.10 counts as newer than 1.9.
function SCR.versionNewer(remote, here)
  local function parts(v)
    local t = {}
    for n in tostring(v or ""):gmatch("%d+") do table.insert(t, tonumber(n)) end
    return t
  end
  local r, h = tostring(remote or ""), tostring(here or "")
  -- Only a genuinely greater version counts. The same version, in
  -- any spelling, is never offered as an update.
  r = r:gsub("^%s+", ""):gsub("%s+$", "")
  h = h:gsub("^%s+", ""):gsub("%s+$", "")
  if r == "" or r == h then return false end
  local a, b = parts(r), parts(h)
  if #a == 0 then return false end
  for i = 1, math.max(#a, #b) do
    local x, y = a[i] or 0, b[i] or 0
    if x > y then return true end
    if x < y then return false end
  end
  return false
end

-- GitHub's raw host caches for a few minutes. A changing query
-- string is a different cache key, so the app always reads the
-- current file. It stays valid if the address already has one.
function SCR.withCacheBuster(url)
  local u = tostring(url or "")
  if u == "" then return u end
  local t = 0
  pcall(function() t = tonumber(os.time()) or 0 end)
  if t == 0 then
    ST.cacheTick = (tonumber(ST.cacheTick) or 0) + 1
    t = ST.cacheTick
  end
  local sep = "?"
  if u:find("?", 1, true) then sep = "&" end
  return u .. sep .. "t=" .. tostring(t)
end

function SCR.closeUpdate()
  pcall(function() if ST.updateDlg then ST.updateDlg.dismiss() end end)
  ST.updateDlg = nil
end

function SCR.openUpdateLink(dl)
  local link = tostring(dl or "")
  if link == "" then
    UI.speak("The update has no download address. Ask for the new file.", true)
    return
  end
  local ok = pcall(function()
    local i = Intent(Intent.ACTION_VIEW)
    i.setData(Uri.parse(link))
    APP.ctx.startActivity(i)
  end)
  if ok then
    UI.speak("Opening the new version in your browser. Save the file, then open it in AndroLua.", true)
  else
    UI.speak("The browser could not be opened. The address is in the update file.", true)
  end
end

-- The update box: what is new, Update now, Later.
function SCR.showUpdate(ver, notes, dl)
  if ST.updateDlg then return end
  local v = tostring(ver or "")
  local n = tostring(notes or "")
  UI.speak("A new version is available. Version " .. v .. ".", true)

  local made = false
  pcall(function()
    local box = LinearLayout(APP.ctx)
    box.setOrientation(1)
    pcall(function() box.setPadding(UI.dp(18), UI.dp(18), UI.dp(18), UI.dp(18)) end)

    local t1 = TextView(APP.ctx)
    t1.setText("Update available")
    pcall(function() t1.setTextSize(UI.spSize(22)); t1.setTypeface(Typeface.DEFAULT_BOLD) end)
    pcall(function() t1.setFocusable(true) end)
    pcall(function() t1.setContentDescription("Update available") end)
    box.addView(t1)

    local t2 = TextView(APP.ctx)
    t2.setText("Version " .. v .. " is available. You have " .. tostring(APP.VER_NUM) .. ".")
    pcall(function() t2.setTextSize(UI.spSize(17)); t2.setPadding(0, UI.dp(8), 0, UI.dp(4)) end)
    pcall(function() t2.setFocusable(true) end)
    pcall(function() t2.setContentDescription("Version " .. v .. " is available. You have " .. tostring(APP.VER_NUM) .. ".") end)
    box.addView(t2)

    if n ~= "" then
      local t3 = TextView(APP.ctx)
      t3.setText("What is new: " .. n)
      pcall(function() t3.setTextSize(UI.spSize(16)); t3.setPadding(0, UI.dp(4), 0, UI.dp(8)) end)
      pcall(function() t3.setFocusable(true) end)
      pcall(function() t3.setContentDescription("What is new. " .. n) end)
      box.addView(t3)
    end

    box.addView(UI.bigButton("Update now",
      "Update now. Downloads the new version and installs it here.",
      function()
        SCR.closeUpdate()
        SCR.startUpdate(dl)
      end))

    box.addView(UI.bigButton("Later",
      "Later. This is asked again the next time the app opens.",
      function()
        SCR.closeUpdate()
        UI.speak("Later. I will ask again the next time the app opens.", true)
      end))

    local sv = ScrollView(APP.ctx)
    sv.addView(box)

    local d = LuaDialog(APP.ctx)
    d.setView(sv)
    pcall(function() d.setCanceledOnTouchOutside(false) end)
    pcall(function()
      d.setOnCancelListener(luajava.createProxy("android.content.DialogInterface$OnCancelListener", {
        onCancel = function() ST.updateDlg = nil end
      }))
    end)
    d.show()
    ST.updateDlg = d
    made = true
  end)

  if not made then
    APP.log("update dialog could not be shown")
    UI.speakQueue("Version " .. v .. " is available. Open your copy of the app to update it.")
  end
end

-- One quiet request. Silent on every failure, unless he pressed
-- the button in About himself.
function SCR.checkUpdate(manual)
  local url = tostring(APP.UPDATE_URL or "")
  url = url:gsub("^%s+", ""):gsub("%s+$", "")
  if url == "" then
    if manual then
      UI.speak("No update address is set yet. Put your version dot json link at the top of the script, on the UPDATE URL line, and this button will check it.", true)
    end
    return
  end
  if ST.updateChecking then return end
  ST.updateChecking = true
  if manual then UI.speak("Checking for updates.", true) end

  NET.getAsync(SCR.withCacheBuster(url), function(ok, body, code, err)
    ST.updateChecking = false
    if not ok or not body or tostring(body) == "" then
      APP.log("update check failed: " .. tostring(code) .. " " .. tostring(err))
      if manual then UI.speak("Could not check for updates right now. Check the internet connection.", true) end
      return
    end
    local obj = NET.jObj(body)
    local rv = NET.jStr(obj, "version", "")
    if rv == "" then
      APP.log("update file has no version field")
      if manual then UI.speak("The update file could not be read.", true) end
      return
    end
    if not SCR.versionNewer(rv, APP.VER_NUM) then
      if manual then UI.speak("You have the newest version, " .. tostring(APP.VER_NUM) .. ".", true) end
      return
    end
    local dl = NET.jStr(obj, "url", "")
    if dl == "" then dl = tostring(APP.DOWNLOAD_URL or "") end
    SCR.showUpdate(rv, NET.jStr(obj, "notes", ""), dl)
  end)
end


-- ------------------------------------------------------------
-- 10c2. INSTALLING THE UPDATE INSIDE THE APP
-- ------------------------------------------------------------
-- The new file is downloaded to the app's own private folder, so
-- no storage permission is needed, checked, and then loaded with
-- dofile. The new copy defines its own globals and opens its own
-- home screen, so it takes over from the old one.

function SCR.updatePath()
  local p = nil
  pcall(function()
    local d = APP.ctx.getFilesDir()
    if d then p = tostring(d.getAbsolutePath()) .. "/update.lua" end
  end)
  return p
end

function SCR.writeTextFile(path, text)
  local ok = pcall(function()
    local out = FileOutputStream(File(tostring(path)))
    out.write(String(tostring(text)).getBytes("UTF-8"))
    out.flush()
    out.close()
  end)
  return ok
end

function SCR.readTextFile(path)
  local out = nil
  pcall(function()
    local f = io.open(tostring(path), "rb")
    if f then out = f:read("*a"); f:close() end
  end)
  return out
end

-- Rename is atomic, so a half written file can never be taken for
-- a good one. If a build will not rename, the file is written in
-- place instead and the temporary one removed.
function SCR.moveFile(from, to)
  local moved = false
  pcall(function()
    moved = File(tostring(from)).renameTo(File(tostring(to))) == true
  end)
  if moved then return true end
  local text = SCR.readTextFile(from)
  if not text then return false end
  if not SCR.writeTextFile(to, text) then return false end
  pcall(function() os.remove(tostring(from)) end)
  return true
end

-- A real copy of this app is big and carries its own name. A
-- short answer, or an error page, is not a new version.
function SCR.looksLikeApp(text)
  local t = tostring(text or "")
  if #t < 5000 then return false end
  if not t:find("Online High Quality Music Player Center", 1, true) then return false end
  return true
end

function SCR.startUpdate(link)
  if ST.updating then return end
  local url = tostring(link or "")
  if url == "" then
    UI.speak("The update has no download address. Ask for the new file.", true)
    return
  end
  local path = SCR.updatePath()
  if not path then
    UI.speak("The update cannot be saved on this phone. I am opening it in your browser instead.", true)
    SCR.openUpdateLink(url)
    return
  end

  ST.updating = true
  UI.speak("Downloading the update. Please wait.", true)

  local finished = false
  local function failed(why)
    if finished then return end
    finished = true
    ST.updating = false
    APP.log("update download failed: " .. tostring(why))
    UI.speak("The update could not be downloaded. I am opening it in your browser instead.", true)
    SCR.openUpdateLink(url)
  end

  UI.later(90000, function() failed("took too long") end)

  NET.getAsync(SCR.withCacheBuster(url), function(ok, body, code, err)
    if finished then return end
    if not ok or not body then
      failed("code " .. tostring(code))
      return
    end
    if not SCR.looksLikeApp(body) then
      failed("the download is not this app")
      return
    end
    local tmp = path .. ".tmp"
    if not SCR.writeTextFile(tmp, body) then
      failed("could not save it")
      return
    end
    -- Read it back before it counts: a cut off write is not an
    -- update.
    local back = SCR.readTextFile(tmp)
    if not back or #back ~= #tostring(body) then
      pcall(function() os.remove(tmp) end)
      failed("the saved copy is not complete")
      return
    end
    if not SCR.moveFile(tmp, path) then
      failed("could not put the update in place")
      return
    end
    finished = true
    ST.updating = false
    APP.log("update saved to " .. path)
    UI.speak("Updating now.", true)
    local started = pcall(function()
      task(1200, function() pcall(SCR.switchToUpdate, path, url) end)
    end)
    if not started then pcall(SCR.switchToUpdate, path, url) end
  end)
end

-- Everything the old copy owns is stopped and cleared first, so
-- the old timers and the old ticker cannot fight the new copy.
function SCR.switchToUpdate(path, link)
  if ST.switched then return end
  ST.switched = true
  ST.handingOver = true
  APP.log("update: switching to " .. tostring(path))

  pcall(PLY.shutdown)
  pcall(PLY.stopTicker)
  pcall(function() if ST.handler then ST.handler.removeCallbacksAndMessages(nil) end end)
  pcall(UI.closeAllDialogs)
  pcall(function() if ST.ttsObj then ST.ttsObj.stop(); ST.ttsObj.shutdown(); ST.ttsObj = nil end end)
  pcall(function() if ST.toneGen then ST.toneGen.release(); ST.toneGen = nil end end)

  -- Keep the old tables in case the new file will not load.
  local saved = {
    APP = APP, CFG = CFG, ST = ST, UI = UI, NET = NET, MUS = MUS,
    PLY = PLY, SCR = SCR, AUDIO = AUDIO, LIB = LIB
  }

  local ok, err = pcall(function() dofile(tostring(path)) end)
  if ok then
    -- The new copy is running and has opened its own screen. The
    -- old one stops here and does nothing more, ever.
    return
  end

  -- It would not load. Put the old copy back, say so, and never
  -- leave him with an empty screen.
  APP.log("update: the new file would not load: " .. tostring(err))
  for k, v in pairs(saved) do _G[k] = v end
  ST.switched = false
  ST.handingOver = false
  pcall(function() AUDIO.initTtsEngine(nil, nil) end)
  pcall(SCR.home)
  UI.speak("The update could not be installed. The old version is still running. I am opening the download in your browser instead.", true)
  pcall(function() SCR.openUpdateLink(tostring(link or APP.DOWNLOAD_URL or "")) end)
end

-- ------------------------------------------------------------
-- 10c. ABOUT  (how to use it, and Check for updates)
-- ------------------------------------------------------------
function SCR.about()
  ST.screen = "about"
  local root, body, ids = UI.frame("About")

  local lines = {
    "Online High Quality Music Player Center.",
    APP.DEV,
    APP.VER .. ", build " .. tostring(APP.BUILD) .. ".",
    " ",
    "How to use it.",
    "1. Online Music Player. Type a song name and press Search, or press Voice Search and say the song name. Full length songs are listed first. If a song only exists as a 30 second preview, the result says so.",
    "2. Video Player. Shows the video files on this phone, or lets you pick one. Press one to play it.",
    "3. Describe, on the video player, uses your Gemini API key to say what is happening in the video. It speaks English first. Then press Describe in Hindi or Describe in Bengali to hear the same description in that language. The key and the language go in Settings.",
    "4. The player screen has the title, a seek bar, Previous, Play or Pause, Next, Stop, and a More options button with playback speed, equalizer presets, bass, treble, volume boost and the other effects. Volume boost goes from normal up to 300 percent, and Reset all effects puts everything back to normal.",
    "5. Offline Music Player lists the audio files on this phone. Press one to play it.",
    "6. Playback keeps going when you leave the player screen, so you can keep listening while you look through a list.",
    "7. Stop is the way to stop. It is the Stop button on the player screen, and the Stop button on the notification. Closing the app from Recents also stops it.",
    "8. The Back key goes one level at a time. From the player it goes back to the list, from a list it goes back to home, and on the home screen it asks whether you really want to exit.",
    "9. Sounds. The app plays a short welcome sound when it opens and a quiet tick when you press a button. Settings has Sounds on or off.",
    " ",
    "Updates.",
    "This copy is version " .. tostring(APP.VER_NUM) .. ". When it opens, it can check one web address for a newer version, and if there is one it shows Update available with an Update now button. Update now downloads the new version inside the app, checks it, and switches to it there, so there is no browser and no file to save. If the download or the switch fails, it says so, keeps this version running, and opens the download in your browser instead. Later means it will ask again the next time the app opens.",
    "To turn updates on, for yourself or for anyone you share this with. One. Make a public repository on GitHub. Two. Put this .lua file in it. Three. Put a file called version.json next to it, containing the version number, the download link of the .lua, and what is new. Four. Paste the two raw links at the top of the script, on the UPDATE URL line and the DOWNLOAD URL line. That is all. Everyone using the app is then offered the new version when they open it. If those two lines are empty, the app never checks anything and never says a word about updates."
  }
  for _, s in ipairs(lines) do
    body.addView(UI.plainText(s, 16, false))
  end

  body.addView(UI.bigButton("Send feedback",
    "Send feedback. Opens Telegram in the chat where you can send a voice note or a message.",
    function()
      UI.speak("Opening Telegram so you can send feedback.", true)
      local opened = pcall(function()
        local i = Intent(Intent.ACTION_VIEW)
        i.setData(Uri.parse("https://t.me/instinct_telegram_bot"))
        i.addFlags(0x10000000)
        APP.ctx.startActivity(i)
      end)
      if not opened then
        UI.speak("Telegram could not be opened. Check that it is installed, then try again.", true)
      end
    end))

  body.addView(UI.bigButton("Check for updates", "Check for updates",
    function() SCR.checkUpdate(true) end))

  body.addView(UI.bigButton("Back to home", "Back to home", function() SCR.home() end))

  ST.ids = ids
  UI.openScreen(root, "About", "How to use this app.")
end

-- ------------------------------------------------------------
-- 10d. VIDEO PLAYER  (offline only: video files on this phone)
-- ------------------------------------------------------------
function SCR.videoPerm()
  if Build.VERSION.SDK_INT >= 33 then return "android.permission.READ_MEDIA_VIDEO" end
  return "android.permission.READ_EXTERNAL_STORAGE"
end

function SCR.video()
  ST.screen = "video"
  local root, body, ids = UI.frame("Video Player")

  body.addView(UI.plainText("These are the video files stored on this phone. Press one to play it.", 16, false))

  body.addView(UI.bigButton("Show my videos", "Show my videos",
    function()
      if APP.askPerm(SCR.videoPerm(), "your videos") then
        SCR.loadLocalVideos(ids)
      end
    end))

  body.addView(UI.bigButton("Pick a video file",
    "Pick a video file from this phone.",
    function() SCR.pickVideoFile() end))

  body.addView(UI.bigButton("Back to home", "Back to home", function() SCR.home() end))

  local st = UI.plainText("", 16, false)
  body.addView(st)
  ids.tv_status = st

  local list = UI.loadAccessible({
    LinearLayout, id = "ll_vids", orientation = "vertical", layout_width = "fill"
  }, ids)
  body.addView(list)
  ids.ll_vids = list

  ST.ids = ids
  UI.openScreen(root, "Video player",
    "Press Show my videos to list the videos on this phone, or Pick a video file.")

  if APP.hasPerm(SCR.videoPerm()) then
    if ST.lastVideoTracks and #ST.lastVideoTracks > 0 then
      SCR.renderLocalVideos(ids, ST.lastVideoTracks)
      pcall(function() ids.tv_status.setText(tostring(#ST.lastVideoTracks) .. " video files") end)
    else
      SCR.loadLocalVideos(ids)
    end
  else
    UI.speakQueue("Press Show my videos to allow access to your videos.")
  end
end

function SCR.renderLocalVideos(ids, tracks)
  UI.clearList(ids.ll_vids)
  local shown = math.min(#tracks, 300)
  for i = 1, shown do
    local t = tracks[i]
    ids.ll_vids.addView(UI.listButton(i, t.title, UI.fmtMs(t.durMs),
      function() SCR.playVideo(tracks, i) end))
  end
end

function SCR.loadLocalVideos(ids)
  pcall(function() ids.tv_status.setText("Reading your videos") end)
  local rows = {}
  pcall(function()
    local V = APP.cls("android.provider.MediaStore$Video$Media")
    local uri = V.EXTERNAL_CONTENT_URI
    local cur = APP.ctx.getContentResolver().query(uri, nil, nil, nil, V.TITLE .. " ASC")
    if cur then
      local iId = cur.getColumnIndex("_id")
      local iTt = cur.getColumnIndex("title")
      local iDu = cur.getColumnIndex("duration")
      local guard = 0
      while cur.moveToNext() and guard < 2000 do
        guard = guard + 1
        local id, ttl, du = -1, "", 0
        if iId >= 0 then id = cur.getLong(iId) end
        if iTt >= 0 then ttl = tostring(cur.getString(iTt) or "") end
        if iDu >= 0 then du = cur.getLong(iDu) end
        if ttl == "" then ttl = "Video file" end
        if id >= 0 then
          table.insert(rows, { id = id, title = ttl, durMs = du })
        end
      end
      cur.close()
    end
  end)

  UI.clearList(ids.ll_vids)
  if #rows == 0 then
    pcall(function() ids.tv_status.setText("No video files found") end)
    UI.speak("No video files were found on this phone. Check that the video permission is allowed, or press Pick a video file.", true)
    return
  end

  local tracks = {}
  for _, r in ipairs(rows) do
    local cu = ""
    pcall(function()
      cu = tostring(APP.cls("android.content.ContentUris").withAppendedId(
        APP.cls("android.provider.MediaStore$Video$Media").EXTERNAL_CONTENT_URI, r.id))
    end)
    table.insert(tracks, {
      title = r.title, artist = "On this phone", art = "", durMs = r.durMs,
      url = cu, source = "On this phone", full = true
    })
  end

  ST.lastVideoTracks = tracks
  SCR.renderLocalVideos(ids, tracks)
  pcall(function() ids.tv_status.setText(tostring(#tracks) .. " video files") end)
  UI.speakQueue(tostring(#tracks) .. " video files found on this phone.")
end

function SCR.pickVideoFile()
  UI.speak("Choose a video file.", true)
  local ok = pcall(function()
    local i = Intent(Intent.ACTION_OPEN_DOCUMENT)
    i.addCategory(Intent.CATEGORY_OPENABLE)
    i.setType("video/*")
    if activity and activity.startActivityForResult then
      activity.startActivityForResult(i, APP.REQ_VIDEO)
    elseif service and service.startActivityForResult then
      service.startActivityForResult(i, APP.REQ_VIDEO)
    end
  end)
  if not ok then
    UI.error("This phone would not open the file chooser. Use Show my videos instead.")
  end
end

function SCR.playPickedVideo(uri)
  local u = tostring(uri)
  local name = u:match("([^/]+)$") or "Your video"
  pcall(function() name = tostring(APP.cls("java.net.URLDecoder").decode(name, "UTF-8")) end)
  local t = { title = name, artist = "On this phone", art = "", durMs = 0, url = u, full = true }
  PLY.play(t, { t }, 1, true)
end

function SCR.playVideo(list, index)
  local t = list[index]
  if not t then return end
  CFG.lastVideoUrl = tostring(t.url or "")
  CFG.save()
  PLY.play(t, list, index, true)
end

-- ============================================================
-- ONLINE VIDEO, KEPT FOR LATER AND NOT USED BY ANY SCREEN
-- ============================================================
-- This is the archive.org search that used to sit on the Video
-- Player screen. It is left here because Aditya wants online
-- video again later, with options. Nothing calls it, so the app
-- makes no video request over the network.
function SCR.videoSearchOnlineLegacy(ids)
  local txt = ""
  pcall(function() txt = tostring(ids.ed_v.getText().toString()) end)
  txt = txt:gsub("^%s+", ""):gsub("%s+$", "")
  if txt == "" then
    UI.speak("Type a link or search words first.", true)
    return
  end
  if txt:lower():sub(1, 4) == "http" then
    local t = { title = "Your video", url = txt, artist = "Online video", art = "", durMs = 0 }
    SCR.playVideo({ t }, 1)
    return
  end
  UI.speak("Searching video. Please wait.", true)
  UI.clearList(ids.ll_vres)
  local url = "https://archive.org/advancedsearch.php?q="
    .. NET.urlEncode(txt .. " AND mediatype:movies")
    .. "&fl%5B%5D=identifier&fl%5B%5D=title&rows=12&page=1&output=json"
  NET.getAsync(url, function(ok, body, code, err)
    if not ok then
      APP.log("archive search failed: code=" .. tostring(code) .. " err=" .. tostring(err))
      UI.speak("Could not reach the video search.", true)
      return
    end
    local out = {}
    pcall(function()
      local root = NET.jObj(body)
      local resp = nil
      pcall(function() resp = root.optJSONObject("response") end)
      local docs = nil
      pcall(function() if resp then docs = resp.optJSONArray("docs") end end)
      if docs then
        for i = 0, docs.length() - 1 do
          local d = nil
          pcall(function() d = docs.optJSONObject(i) end)
          if d then
            local ident = NET.jStr(d, "identifier", "")
            local ttl = ""
            pcall(function() ttl = tostring(d.optString("title", "")) end)
            if ident ~= "" then
              table.insert(out, { id = ident, title = MUS.clean(ttl) })
            end
          end
        end
      end
    end)
    if #out == 0 then
      UI.speak("No videos found.", true)
      return
    end
    local tracks = {}
    for i, v in ipairs(out) do
      table.insert(tracks, { title = v.title, artist = "Online video", url = "", art = "", durMs = 0, archiveId = v.id })
    end
    UI.clearList(ids.ll_vres)
    for i, v in ipairs(tracks) do
      ids.ll_vres.addView(UI.listButton(i, v.title, "video",
        function() SCR.openArchiveVideoLegacy(tracks, i) end))
    end
    UI.speak(tostring(#tracks) .. " videos found. Press one to play it.", true)
  end)
end

-- Resolve an archive.org item to a direct mp4 link, then play it.
function SCR.openArchiveVideoLegacy(list, index)
  local t = list[index]
  if not t then return end
  UI.speak("Getting the video link.", true)
  NET.getAsync("https://archive.org/metadata/" .. tostring(t.archiveId), function(ok, body, code, err)
    if not ok then
      APP.log("archive metadata failed: code=" .. tostring(code) .. " err=" .. tostring(err))
      UI.error("Could not get the video link.")
      return
    end
    local best = ""
    pcall(function()
      local root = NET.jObj(body)
      local files = nil
      pcall(function() files = root.optJSONArray("files") end)
      if not files then return end
      for i = 0, files.length() - 1 do
        local f = nil
        pcall(function() f = files.optJSONObject(i) end)
        if f then
          local nm = NET.jStr(f, "name", "")
          local low = nm:lower()
          if low:sub(-4) == ".mp4" then
            if best == "" then best = nm end
            if low:find("512kb") or low:find("h.264") or low:find("360p") then best = nm end
          end
        end
      end
    end)
    if best == "" then
      UI.error("This video has no playable file. Try another one.")
      return
    end
    local enc = best:gsub(" ", "%%20"):gsub("'", "%%27")
    list[index].url = "https://archive.org/download/" .. tostring(t.archiveId) .. "/" .. enc
    SCR.playVideo(list, index)
  end)
end
-- ------------------------------------------------------------
-- 10c. ONLINE MUSIC PLAYER
-- ------------------------------------------------------------
-- Singers that suit him: Hindi first, then Bengali. The id is
-- the JioSaavn artist id. Leave an id empty and the app simply
-- searches that name instead.
SCR.ARTISTS = {
  { name = "Arijit Singh",    id = "459320" },
  { name = "Shreya Ghoshal",  id = "455130" },
  { name = "Jubin Nautiyal",  id = "881158" },
  { name = "Neha Kakkar",     id = "464932" },
  { name = "Atif Aslam",      id = "" },
  { name = "Pritam",          id = "456323" },
  { name = "A.R. Rahman",     id = "456269" },
  { name = "Sonu Nigam",      id = "455125" },
  { name = "KK",              id = "455782" },
  { name = "Darshan Raval",   id = "888127" },
  { name = "Lata Mangeshkar", id = "455109" },
  { name = "Kishore Kumar",   id = "455144" },
  { name = "Anupam Roy",      id = "485944" },
  { name = "Rupam Islam",     id = "460059" }
}

function SCR.online()
  ST.screen = "online"
  local root, body, ids = UI.frame("Online Music Player")

  body.addView(UI.plainText("Type a song name, or press Voice Search. Songs are already here, and the artists are below the list.", 16, false))

  local row = UI.loadAccessible({
    EditText, id = "ed_q", layout_width = "fill", textSize = UI.spSize(17),
    padding = "12dp", hint = "Song name"
  }, ids)
  body.addView(row)
  pcall(function() ids.ed_q.setText(tostring(CFG.lastQuery or "")) end)
  pcall(function() ids.ed_q.setInputType(InputType.TYPE_CLASS_TEXT) end)
  UI.setDesc(ids.ed_q, "Song name. Type what you want to hear.")

  body.addView(UI.bigButton("Search", "Search for the song",
    function() SCR.doSearch(ids, ids.ed_q) end))

  body.addView(UI.bigButton("Voice Search", "Voice Search. Say the song name.",
    function()
      SCR.voiceSearch(function(text)
        pcall(function() ids.ed_q.setText(text) end)
        UI.speak("Searching for " .. text, true)
        SCR.doSearch(ids, ids.ed_q)
      end)
    end))

  local st = UI.plainText("", 16, false)
  body.addView(st)
  ids.tv_status = st

  local list = UI.loadAccessible({
    LinearLayout, id = "ll_res", orientation = "vertical", layout_width = "fill"
  }, ids)
  body.addView(list)
  ids.ll_res = list

  body.addView(UI.plainText("Choose an artist", 17, true))
  local artists = UI.loadAccessible({
    LinearLayout, id = "ll_artists", orientation = "vertical", layout_width = "fill"
  }, ids)
  body.addView(artists)
  ids.ll_artists = artists
  for i, a in ipairs(SCR.ARTISTS) do
    local artist = a
    artists.addView(UI.listButton(i, artist.name,
      "Songs by " .. artist.name,
      function() SCR.loadArtist(ids, artist) end))
  end

  body.addView(UI.bigButton("Back to home", "Back to home", function() SCR.home() end))

  ST.ids = ids
  UI.openScreen(root, "Online music player",
    "Type a song name and press Search, or press Voice Search. The song list and the artists are below.")

  -- Coming back from the player, the same list is still here.
  if ST.lastResults and #ST.lastResults > 0 then
    SCR.renderResults(ids, ST.lastResults)
    pcall(function() ids.tv_status.setText("Results for " .. tostring(ST.lastQuery or "")) end)
  else
    -- A short pause so the screen name is spoken before the list
    -- announces itself, and so the home screen is never held up.
    pcall(function() ids.tv_status.setText("Loading popular songs") end)
    UI.later(450, function() pcall(function() SCR.loadTrending(ids) end) end)
  end
end

-- What is on the screen before he searches anything.
function SCR.loadTrending(ids)
  pcall(function() ids.tv_status.setText("Loading popular songs") end)
  MUS.trending(function(list, msg)
    if not list or #list == 0 then
      pcall(function() ids.tv_status.setText("No songs loaded") end)
      UI.speak("The song list could not be loaded. Type a song name and press Search.", true)
      return
    end
    ST.lastResults = list
    ST.lastQuery = "Trending today"
    SCR.renderResults(ids, list)
    pcall(function() ids.tv_status.setText("Trending today, " .. tostring(#list) .. " songs") end)
    UI.speak(tostring(#list) .. " songs. Press one to play, or choose an artist.", true)
  end)
end

-- One artist tapped: his songs go into the same list, so Next and
-- Previous on the player walk through them.
function SCR.loadArtist(ids, artist)
  local who = tostring(artist.name or "")
  pcall(function() ids.tv_status.setText("Loading songs by " .. who) end)
  UI.clearList(ids.ll_res)
  UI.speak("Loading songs by " .. who, true)
  MUS.artistSongs(artist.id, who, function(list, msg)
    if not list or #list == 0 then
      pcall(function() ids.tv_status.setText(msg or "") end)
      UI.speak("No songs were found for " .. who .. ". Try the search box.", true)
      return
    end
    ST.lastResults = list
    ST.lastQuery = who
    SCR.renderResults(ids, list)
    pcall(function() ids.tv_status.setText(who .. ", " .. tostring(#list) .. " songs") end)
    UI.speak(tostring(#list) .. " songs by " .. who
      .. ". Press one to play, and Next plays the next one.", true)
  end)
end

function SCR.renderResults(ids, list)
  UI.clearList(ids.ll_res)
  for i, t in ipairs(list) do
    local kind = t.full and "full song" or "30 second preview"
    local sub = tostring(t.artist or "") .. ". " .. kind
    if t.quality then sub = sub .. ", " .. tostring(t.quality) end
    sub = sub .. ". " .. tostring(t.source or "")
    ids.ll_res.addView(UI.listButton(i, t.title, sub,
      function() PLY.play(t, list, i, false) end))
  end
end

function SCR.doSearch(ids, ed)
  local q = ""
  pcall(function() q = tostring(ed.getText().toString()) end)
  q = q:gsub("^%s+", ""):gsub("%s+$", "")
  if q == "" then
    UI.speak("Type a song name first.", true)
    return
  end
  UI.clearList(ids.ll_res)
  pcall(function() ids.tv_status.setText("Searching") end)
  UI.speak("Searching for " .. q .. ". Please wait.", true)

  MUS.search(q, function(list, msg)
    pcall(function() ids.tv_status.setText(msg or "") end)
    UI.clearList(ids.ll_res)
    if not list or #list == 0 then
      UI.speak(msg or "No songs found.", true)
      return
    end
    ST.lastResults = list
    ST.lastQuery = q
    SCR.renderResults(ids, list)
    UI.speak(msg or (tostring(#list) .. " results."), true)
    UI.speakQueue("Results are below the search box.")
  end)
end

-- ------------------------------------------------------------
-- 10d. OFFLINE MUSIC PLAYER
-- ------------------------------------------------------------
function SCR.offline()
  ST.screen = "offline"
  local root, body, ids = UI.frame("Offline Music Player")

  body.addView(UI.plainText("These are the audio files stored on this phone. Press one to play it.", 16, false))

  local row = UI.loadAccessible({
    EditText, id = "ed_f", layout_width = "fill", textSize = UI.spSize(16),
    padding = "12dp", hint = "Filter by name, leave empty for all"
  }, ids)
  body.addView(row)
  pcall(function() ids.ed_f.setInputType(InputType.TYPE_CLASS_TEXT) end)
  UI.setDesc(ids.ed_f, "Filter by song name. Leave it empty to see everything.")

  body.addView(UI.bigButton("Show my music", "Show my music",
    function()
      if APP.askPerm(SCR.storagePerm(), "your music files") then
        SCR.loadLocalMusic(ids)
      end
    end))

  body.addView(UI.bigButton("Back to home", "Back to home", function() SCR.home() end))

  local st = UI.plainText("", 16, false)
  body.addView(st)
  ids.tv_status = st

  local list = UI.loadAccessible({
    LinearLayout, id = "ll_files", orientation = "vertical", layout_width = "fill"
  }, ids)
  body.addView(list)
  ids.ll_files = list

  ST.ids = ids
  UI.openScreen(root, "Offline music player",
    "Press Show my music to list the audio files on this phone.")
  if APP.hasPerm(SCR.storagePerm()) then
    if ST.lastLocalTracks and #ST.lastLocalTracks > 0 then
      SCR.renderLocalMusic(ids, ST.lastLocalTracks)
      pcall(function() ids.tv_status.setText(tostring(#ST.lastLocalTracks) .. " audio files") end)
    else
      SCR.loadLocalMusic(ids)
    end
  else
    UI.speakQueue("Press Show my music to allow access to your music files.")
  end
end

function SCR.storagePerm()
  if Build.VERSION.SDK_INT >= 33 then return "android.permission.READ_MEDIA_AUDIO" end
  return "android.permission.READ_EXTERNAL_STORAGE"
end

function SCR.renderLocalMusic(ids, tracks)
  UI.clearList(ids.ll_files)
  local shown = math.min(#tracks, 300)
  for i = 1, shown do
    local t = tracks[i]
    ids.ll_files.addView(UI.listButton(i, t.title,
      tostring(t.artist or "") .. ". " .. UI.fmtMs(t.durMs),
      function() PLY.play(t, tracks, i, false) end))
  end
end

function SCR.loadLocalMusic(ids)
  local filter = ""
  pcall(function() filter = tostring(ids.ed_f.getText().toString()):lower() end)
  pcall(function() ids.tv_status.setText("Reading your music") end)
  local rows = {}
  pcall(function()
    local uri = MediaStore.Audio.Media.EXTERNAL_CONTENT_URI
    local cur = APP.ctx.getContentResolver().query(uri, nil, nil, nil,
      MediaStore.Audio.Media.TITLE .. " ASC")
    if cur then
      local iId = cur.getColumnIndex("_id")
      local iTt = cur.getColumnIndex("title")
      local iAr = cur.getColumnIndex("artist")
      local iDu = cur.getColumnIndex("duration")
      local guard = 0
      while cur.moveToNext() and guard < 2000 do
        guard = guard + 1
        local id, ttl, art, du = -1, "", "", 0
        if iId >= 0 then id = cur.getLong(iId) end
        if iTt >= 0 then ttl = tostring(cur.getString(iTt) or "") end
        if iAr >= 0 then art = tostring(cur.getString(iAr) or "") end
        if iDu >= 0 then du = cur.getLong(iDu) end
        if ttl == "" then ttl = "Audio file" end
        local hit = (filter == "") or (ttl:lower():find(filter, 1, true) ~= nil)
          or (art:lower():find(filter, 1, true) ~= nil)
        if hit and id >= 0 then
          table.insert(rows, { id = id, title = ttl, artist = art, durMs = du })
        end
      end
      cur.close()
    end
  end)

  UI.clearList(ids.ll_files)
  if #rows == 0 then
    pcall(function() ids.tv_status.setText("No audio files found") end)
    UI.speak("No audio files were found on this phone. Check that the storage permission is allowed, then try again.", true)
    return
  end

  local tracks = {}
  for _, r in ipairs(rows) do
    local cu = ""
    pcall(function()
      cu = tostring(APP.cls("android.content.ContentUris").withAppendedId(
        MediaStore.Audio.Media.EXTERNAL_CONTENT_URI, r.id))
    end)
    table.insert(tracks, {
      title = r.title, artist = r.artist, art = "", durMs = r.durMs,
      url = cu, source = "On this phone", full = true
    })
  end

  ST.lastLocalTracks = tracks
  SCR.renderLocalMusic(ids, tracks)
  pcall(function() ids.tv_status.setText(tostring(#tracks) .. " audio files") end)
  UI.speakQueue(tostring(#tracks) .. " audio files found on this phone.")
end

-- ------------------------------------------------------------
-- 10e. VOICE SEARCH
-- ------------------------------------------------------------
function SCR.voiceSearch(onText)
  if not APP.askPerm("android.permission.RECORD_AUDIO", "the microphone") then return end
  local started = false
  pcall(function()
    local SR = APP.cls("android.speech.SpeechRecognizer")
    if not SR then return end
    if not SR.isRecognitionAvailable(APP.ctx) then return end

    if ST.sr then pcall(function() ST.sr.destroy() end); ST.sr = nil end

    local listener = luajava.createProxy("android.speech.RecognitionListener", {
      onReadyForSpeech = function(params)
        UI.speak("Listening. Say the song name.", true)
      end,
      onBeginningOfSpeech = function() end,
      onRmsChanged = function(rms) end,
      onBufferReceived = function(buf) end,
      onEndOfSpeech = function() end,
      onError = function(err)
        pcall(function()
          if ST.sr then ST.sr.destroy(); ST.sr = nil end
        end)
        UI.speak("I did not catch that. Please press Voice Search and try again.", true)
      end,
      onResults = function(bundle)
        pcall(function()
          local list = bundle.getStringArrayList(SpeechRecognizer.RESULTS_RECOGNITION)
          if list and list.size() > 0 then
            local text = tostring(list.get(0))
            UI.speak("You said " .. text, true)
            if onText then onText(text) end
          else
            UI.speak("I did not catch that.", true)
          end
        end)
        pcall(function()
          if ST.sr then ST.sr.destroy(); ST.sr = nil end
        end)
      end,
      onPartialResults = function(bundle) end,
      onEvent = function(t, bundle) end
    })

    ST.sr = SR.createSpeechRecognizer(APP.ctx)
    ST.sr.setRecognitionListener(listener)

    local RI = APP.cls("android.speech.RecognizerIntent")
    local i = Intent(RI.ACTION_RECOGNIZE_SPEECH)
    i.putExtra(RI.EXTRA_LANGUAGE_MODEL, RI.LANGUAGE_MODEL_FREE_FORM)
    i.putExtra(RI.EXTRA_PROMPT, "Say the song name")
    i.putExtra(RI.EXTRA_MAX_RESULTS, 1)
    ST.sr.startListening(i)
    started = true
  end)

  if not started then
    -- Fall back to the system voice input screen.
    pcall(function()
      local RI = APP.cls("android.speech.RecognizerIntent")
      local i = Intent(RI.ACTION_RECOGNIZE_SPEECH)
      i.putExtra(RI.EXTRA_LANGUAGE_MODEL, RI.LANGUAGE_MODEL_FREE_FORM)
      i.putExtra(RI.EXTRA_PROMPT, "Say the song name")
      activity.startActivityForResult(i, APP.REQ_VOICE)
    end)
    UI.speak("Opening voice input.", true)
  end
end
-- ------------------------------------------------------------
-- 10f. THE PLAYER SCREEN
-- ------------------------------------------------------------
function SCR.showPlayer()
  ST.screen = "player"
  local ids = {}

  local root = UI.loadAccessible({
    ScrollView, layout_width = "fill", layout_height = "fill", backgroundColor = "#0F172A",
    { LinearLayout, orientation = "vertical", layout_width = "fill", padding = "14dp",
      { FrameLayout, id = "fl_media", layout_width = "fill", layout_height = "240dp",
        backgroundColor = "#1E293B",
        { ImageView, id = "iv_art", layout_width = "fill", layout_height = "fill" }
      },
      { TextView, id = "tv_title", text = "", textSize = UI.spSize(22),
        textColor = "#F8FAFC", padding = "8dp", focusable = true },
      { TextView, id = "tv_sub", text = "", textSize = UI.spSize(16),
        textColor = "#CBD5E1", padding = "4dp", focusable = true },
      { TextView, id = "tv_state", text = "Loading", textSize = UI.spSize(16),
        textColor = "#93C5FD", padding = "4dp", focusable = true },
      { TextView, id = "tv_time", text = "0:00 of 0:00", textSize = UI.spSize(15),
        textColor = "#E2E8F0", padding = "4dp", focusable = true },
      { SeekBar, id = "sb_pos", layout_width = "fill" },
      { LinearLayout, orientation = "horizontal", layout_width = "fill", padding = "4dp",
        { Button, id = "b_prev", text = "Previous", contentDescription = "Previous track",
          layout_weight = "1", textSize = UI.spSize(14) },
        { Button, id = "b_tog", text = "Pause", contentDescription = "Play or pause",
          layout_weight = "1", textSize = UI.spSize(14) },
        { Button, id = "b_next", text = "Next", contentDescription = "Next track",
          layout_weight = "1", textSize = UI.spSize(14) }
      },
      { LinearLayout, orientation = "horizontal", layout_width = "fill", padding = "4dp",
        { Button, id = "b_back", text = "Back 10 seconds", contentDescription = "Go back 10 seconds",
          layout_weight = "1", textSize = UI.spSize(13) },
        { Button, id = "b_where", text = "Read position", contentDescription = "Read position and state",
          layout_weight = "1", textSize = UI.spSize(13) },
        { Button, id = "b_fwd", text = "Forward 10 seconds", contentDescription = "Go forward 10 seconds",
          layout_weight = "1", textSize = UI.spSize(13) }
      },
      { Button, id = "b_stop", text = "Stop",
        contentDescription = "Stop. Stops the song and removes the notification.",
        layout_width = "fill", textSize = UI.spSize(16) },
      { Button, id = "b_more", text = "More options",
        contentDescription = "More options. Playback speed and equalizer.",
        layout_width = "fill", textSize = UI.spSize(16) },
      { LinearLayout, id = "ll_more", orientation = "vertical", layout_width = "fill",
        { TextView, id = "tv_spd", text = "Playback speed", textSize = UI.spSize(17),
          textColor = "#F8FAFC", padding = "6dp", focusable = true },
        { LinearLayout, id = "ll_speed", orientation = "vertical", layout_width = "fill" },
        { TextView, id = "tv_eq", text = "Equalizer preset", textSize = UI.spSize(17),
          textColor = "#F8FAFC", padding = "6dp", focusable = true },
        { LinearLayout, id = "ll_eq", orientation = "vertical", layout_width = "fill" },
        { TextView, id = "tv_fx", text = "Extra effects", textSize = UI.spSize(17),
          textColor = "#F8FAFC", padding = "6dp", focusable = true },
        { LinearLayout, id = "ll_fx", orientation = "vertical", layout_width = "fill" }
      },
      { Button, id = "b_desc", text = "Describe",
        contentDescription = "Describe. Uses Gemini to say what is happening in this video.",
        layout_width = "fill", textSize = UI.spSize(16) },
      { LinearLayout, id = "ll_desc_lang", orientation = "vertical", layout_width = "fill" },
      { Button, id = "b_home", text = "Back",
        contentDescription = "Back. Returns to the list. Playback continues.",
        layout_width = "fill", textSize = UI.spSize(16) }
    }
  }, ids)

  ST.ids = ids

  -- The video picture lives on a SurfaceView added on top of the
  -- artwork area.
  pcall(function()
    local SV = APP.cls("android.view.SurfaceView")
    local LP = APP.cls("android.widget.FrameLayout$LayoutParams")
    if SV and LP then
      ST.surface = SV(APP.ctx)
      ST.surfaceHolder = ST.surface.getHolder()
      ids.fl_media.addView(ST.surface, LP(-1, -1))
    end
  end)

  pcall(function()
    local ST_ = APP.cls("android.widget.ImageView$ScaleType")
    if ST_ then ids.iv_art.setScaleType(ST_.CENTER_CROP) end
  end)
  pcall(function() ids.sb_pos.setMax(1000) end)

  UI.makeHeading(ids.tv_title)
  UI.setDesc(ids.tv_title, "Now playing")
  UI.setDesc(ids.sb_pos, "Seek bar. Slide to jump to another point in the song.")
  UI.setDesc(ids.tv_state, "Playback state")
  UI.setDesc(ids.tv_time, "Position")

  UI.onClick(ids.b_prev,  function() PLY.prev() end, "Previous")
  UI.onClick(ids.b_tog,   function() PLY.toggle() end, "Play or pause")
  UI.onClick(ids.b_next,  function() PLY.next() end, "Next")
  UI.onClick(ids.b_back,  function() PLY.skip(-10000) end, "Back 10 seconds")
  UI.onClick(ids.b_fwd,   function() PLY.skip(10000) end, "Forward 10 seconds")
  UI.onClick(ids.b_where, function() PLY.readPosition() end, "Read position")
  UI.onClick(ids.b_stop,  function() PLY.stop() end, "Stop")
  UI.onClick(ids.b_home,  function() SCR.goBack() end, "Back")
  UI.onClick(ids.b_desc,  function() SCR.describe() end, "Describe")

  pcall(function()
    ids.sb_pos.setOnSeekBarChangeListener(luajava.createProxy(
      "android.widget.SeekBar$OnSeekBarChangeListener", {
        onProgressChanged = function(sb, prog, fromUser) end,
        onStartTrackingTouch = function(sb) end,
        onStopTrackingTouch = function(sb)
          local p = 0
          pcall(function() p = sb.getProgress() end)
          PLY.seekTo(p)
          UI.speak("Jumped to " .. UI.fmtMs(p), true)
        end
      }))
  end)

  -- More options starts closed so the screen reader is not
  -- flooded with equalizer buttons.
  pcall(function() ids.ll_more.setVisibility(8) end)
  UI.onClick(ids.b_more, function()
    local vis = 8
    pcall(function() vis = ids.ll_more.getVisibility() end)
    if vis == 8 then
      pcall(function() ids.ll_more.setVisibility(0) end)
      SCR.buildSpeed(ids)
      SCR.buildEq(ids)
      SCR.buildFx(ids)
      UI.speak("More options. Playback speed, equalizer preset, extra effects.", true)
      UI.speakQueue("Bass is " .. tostring(math.floor(tonumber(CFG.bassLevel) or 0))
        .. " percent, treble is " .. tostring(math.floor(tonumber(CFG.trebleLevel) or 0))
        .. " percent, volume boost is " .. tostring(math.floor(tonumber(CFG.boostPercent) or 100))
        .. " percent.")
    else
      pcall(function() ids.ll_more.setVisibility(8) end)
      UI.speak("More options closed.", true)
    end
  end, "More options")

  if ST.mode ~= "video" then
    pcall(function() ids.b_desc.setVisibility(8) end)
  end

  if ST.mode == "video" then
    pcall(function() ids.iv_art.setVisibility(8) end)
    pcall(function() if ST.surface then ST.surface.setVisibility(0) end end)
  else
    pcall(function() ids.iv_art.setVisibility(0) end)
    pcall(function() if ST.surface then ST.surface.setVisibility(8) end end)
  end

  SCR.refreshPlayerTexts()
  SCR.refreshPlayButton()

  local nm = tostring((ST.cur and ST.cur.title) or "track")
  UI.openScreen(root, nil)
  UI.speak("Loading " .. nm, true)

end

function SCR.refreshPlayerTexts()
  local ids = ST.ids
  local t = ST.cur
  if not ids or not t then return end
  pcall(function() ids.tv_title.setText(tostring(t.title or "")) end)
  pcall(function() ids.tv_title.setContentDescription("Now playing " .. tostring(t.title or "")) end)
  local sub = tostring(t.artist or "")
  if t.quality then sub = sub .. ", " .. tostring(t.quality) end
  if t.source then sub = sub .. " - " .. tostring(t.source) end
  pcall(function() ids.tv_sub.setText(sub) end)
  pcall(function() ids.tv_sub.setContentDescription(sub) end)
  PLY.setStatusLine()
end

function SCR.refreshPlayButton()
  local ids = ST.ids
  if not ids or not ids.b_tog then return end
  local label = ST.isPlaying and "Pause" or "Play"
  pcall(function() ids.b_tog.setText(label) end)
  pcall(function() ids.b_tog.setContentDescription(label .. ". Playback button.") end)
end

function SCR.buildSpeed(ids)
  UI.clearList(ids.ll_speed)
  local speeds = { 0.5, 0.75, 1.0, 1.25, 1.5, 2.0 }
  for _, s in ipairs(speeds) do
    local label = string.format("%.2f times", s)
    if math.abs(s - 1.0) < 0.001 then label = "1.00 times, normal speed" end
    ids.ll_speed.addView(UI.smallButton(label, "Playback speed " .. label,
      function() PLY.setSpeed(s) end))
  end
end

function SCR.buildEq(ids)
  UI.clearList(ids.ll_eq)
  local made = 0
  pcall(function()
    if not ST.eq then return end
    local n = ST.eq.getNumberOfPresets()
    for i = 0, n - 1 do
      local nm = tostring(ST.eq.getPresetName(i))
      ids.ll_eq.addView(UI.smallButton(nm, "Equalizer preset " .. nm,
        function()
          local ok = pcall(function() ST.eq.usePreset(i) end)
          CFG.eqPreset = i
          CFG.save()
          -- A preset rewrites the bands, so put bass and treble
          -- back on top.
          PLY.applyBass()
          PLY.applyTreble()
          if ok then
            UI.speak("Equalizer preset " .. nm, true)
          else
            UI.speak("This preset did not apply.", true)
          end
        end))
      made = made + 1
    end
  end)
  if made == 0 then
    ids.ll_eq.addView(UI.plainText("Start a song first, then the equalizer presets appear here.", 15, false))
  end
end

function SCR.buildFx(ids)
  UI.clearList(ids.ll_fx)

  ids.ll_fx.addView(UI.smallButton("Bass up", "Bass up", function()
    CFG.bassLevel = math.min(200, (tonumber(CFG.bassLevel) or 0) + 20)
    CFG.save()
    PLY.applyBass()
    UI.speak("Bass " .. tostring(math.floor(CFG.bassLevel)) .. " percent.", true)
  end))

  ids.ll_fx.addView(UI.smallButton("Bass down", "Bass down", function()
    CFG.bassLevel = math.max(0, (tonumber(CFG.bassLevel) or 0) - 20)
    CFG.save()
    PLY.applyBass()
    UI.speak("Bass " .. tostring(math.floor(CFG.bassLevel)) .. " percent.", true)
  end))

  ids.ll_fx.addView(UI.smallButton("Treble up", "Treble up", function()
    CFG.trebleLevel = math.min(200, (tonumber(CFG.trebleLevel) or 0) + 20)
    CFG.save()
    PLY.applyTreble()
    UI.speak("Treble " .. tostring(math.floor(CFG.trebleLevel)) .. " percent.", true)
  end))

  ids.ll_fx.addView(UI.smallButton("Treble down", "Treble down", function()
    CFG.trebleLevel = math.max(0, (tonumber(CFG.trebleLevel) or 0) - 20)
    CFG.save()
    PLY.applyTreble()
    UI.speak("Treble " .. tostring(math.floor(CFG.trebleLevel)) .. " percent.", true)
  end))

  ids.ll_fx.addView(UI.smallButton("Volume boost up", "Volume boost up", function()
    CFG.boostPercent = math.min(300, (tonumber(CFG.boostPercent) or 100) + 50)
    CFG.save()
    PLY.applyBoost()
    UI.speak("Volume boost " .. tostring(math.floor(CFG.boostPercent)) .. " percent.", true)
  end))

  ids.ll_fx.addView(UI.smallButton("Volume boost down", "Volume boost down", function()
    CFG.boostPercent = math.max(100, (tonumber(CFG.boostPercent) or 100) - 50)
    CFG.save()
    PLY.applyBoost()
    if CFG.boostPercent <= 100 then
      UI.speak("Volume boost off. Normal volume.", true)
    else
      UI.speak("Volume boost " .. tostring(math.floor(CFG.boostPercent)) .. " percent.", true)
    end
  end))

  ids.ll_fx.addView(UI.smallButton("Surround on or off", "Surround sound on or off", function()
    local on = (tonumber(CFG.virtLevel) or 0) > 0
    CFG.virtLevel = on and 0 or 800
    CFG.save()
    pcall(function()
      if ST.virt then
        ST.virt.setEnabled(not on)
        ST.virt.setStrength(CFG.virtLevel)
      end
    end)
    UI.speak(on and "Surround off." or "Surround on.", true)
  end))

  ids.ll_fx.addView(UI.smallButton("Reverb next", "Next reverb effect", function()
    local names = { "Off", "Small room", "Medium room", "Large room",
                    "Medium hall", "Large hall", "Plate" }
    local cur = tonumber(CFG.reverbPreset) or 0
    cur = cur + 1
    if cur > 6 then cur = 0 end
    CFG.reverbPreset = cur
    CFG.save()
    pcall(function()
      if ST.reverb then
        ST.reverb.setEnabled(cur > 0)
        if cur > 0 then ST.reverb.setPreset(cur) end
      end
    end)
    UI.speak("Reverb " .. tostring(names[cur + 1] or "off"), true)
  end))

  ids.ll_fx.addView(UI.smallButton("Reset all effects", "Reset all sound effects", function()
    CFG.bassLevel, CFG.trebleLevel = 0, 0
    CFG.virtLevel, CFG.reverbPreset, CFG.eqPreset = 0, 0, -1
    CFG.boostPercent = 100
    CFG.save()
    PLY.applyBass()
    PLY.applyTreble()
    PLY.applyBoost()
    pcall(function() if ST.virt then ST.virt.setEnabled(false) end end)
    pcall(function() if ST.reverb then ST.reverb.setEnabled(false) end end)
    UI.speak("Everything back to normal. Bass, treble and volume boost at normal.", true)
  end))
end

-- ------------------------------------------------------------
-- 10g. DESCRIBE THE VIDEO, THEN SAY IT IN ANOTHER LANGUAGE
-- ------------------------------------------------------------
SCR.LANGS = {
  { name = "English", code = "en" },
  { name = "Hindi",   code = "hi" },
  { name = "Bengali", code = "bn" }
}

function SCR.langCode(name)
  for _, l in ipairs(SCR.LANGS) do
    if l.name == tostring(name) then return l.code end
  end
  return "en"
end

-- The three language buttons, shown once a description exists.
function SCR.showDescLangs()
  local ids = ST.ids
  if not ids or not ids.ll_desc_lang then return end
  UI.clearList(ids.ll_desc_lang)
  ids.ll_desc_lang.addView(UI.plainText("Describe in", 16, true))
  for _, l in ipairs(SCR.LANGS) do
    ids.ll_desc_lang.addView(UI.smallButton("Describe in " .. l.name,
      "Describe in " .. l.name .. ". Says the description of this video in " .. l.name .. ".",
      function() SCR.describeIn(l.name) end))
  end
end

function SCR.describeIn(langName)
  if not ST.lastDescribe or ST.lastDescribe == "" then
    UI.speak("Press Describe first, then choose a language.", true)
    return
  end
  CFG.describeLang = tostring(langName)
  CFG.save()
  if langName == "English" then
    UI.speak(tostring(ST.lastDescribe), true)
    return
  end
  local key = tostring(CFG.geminiKey or "")
  if key == "" then
    UI.speak("There is no Gemini API key yet. Open Settings and paste it.", true)
    return
  end
  UI.speak("Translating into " .. tostring(langName) .. ". Please wait.", true)
  SCR.sendGemini(key, SCR.translateBody(ST.lastDescribe, langName), function(r)
    if r and r.ok and r.text ~= "" then
      ST["lastDescribe" .. tostring(langName)] = r.text
      UI.speakLang(r.text, SCR.langCode(langName), langName)
      SCR.showTranslatedText(r.text)
    else
      UI.error((r and r.msg) or ("Could not translate into " .. tostring(langName) .. "."))
    end
  end)
end

-- Keep the translated words on screen too, so they are readable
-- as well as spoken.
function SCR.showTranslatedText(text)
  local ids = ST.ids
  if not ids then return end
  pcall(function()
    if not ids.tv_trans then
      local tv = TextView(APP.ctx)
      tv.setTextSize(UI.spSize(16))
      tv.setFocusable(true)
      ids.ll_desc_lang.addView(tv)
      ids.tv_trans = tv
    end
    ids.tv_trans.setText(tostring(text))
    ids.tv_trans.setContentDescription(tostring(text))
  end)
end

function SCR.describe()
  if ST.mode ~= "video" then
    UI.speak("Describe works on the video player.", true)
    return
  end
  if not ST.cur or not ST.cur.url or tostring(ST.cur.url) == "" then
    UI.speak("Play a video first.", true)
    return
  end
  local prob = SCR.geminiKeyProblem()
  if prob then
    UI.speak(prob, true)
    return
  end
  local key = SCR.geminiKeyClean()

  UI.speak("Looking at the video. Please wait.", true)
  local said = false
  UI.later(45000, function()
    if said then return end
    said = true
    UI.error("Describe is taking too long. Check the internet connection and try again.")
  end)

  local url = tostring(ST.cur.url)
  local pos = 0
  pcall(function() if ST.mp then pos = ST.mp.getCurrentPosition() end end)

  -- The video is a file on this phone, so the frames are taken
  -- right here, on the main thread. Only the Gemini request goes
  -- out, and that one uses the Http path that works.
  local frames = SCR.grabFrames(url, pos)
  if not frames or not frames.ok or not frames.frames or #frames.frames == 0 then
    said = true
    UI.error("Could not read a picture from this video.")
    return
  end

  SCR.sendGemini(key, SCR.describeBody(frames.frames), function(r)
    if said then return end
    said = true
    if not (r and r.ok and r.text and tostring(r.text) ~= "") then
      UI.error((r and r.msg) or "Gemini did not answer.")
      return
    end
    ST.lastDescribe = tostring(r.text)
    UI.speak(ST.lastDescribe, true)
    SCR.showDescLangs()
    local saved = tostring(CFG.describeLang or "English")
    if saved ~= "English" then
      UI.speakQueue("Your saved language is " .. saved .. ". Press Describe in " .. saved .. " to hear it.")
    else
      UI.speakQueue("For the same description in Hindi, press Describe in Hindi. For Bengali, press Describe in Bengali.")
    end
  end)
end

-- Take three pictures out of the video at the current position.
function SCR.grabFrames(url, posMs)
  local out = { ok = false, frames = {} }
  pcall(function()
    local MMR = APP.cls("android.media.MediaMetadataRetriever")
    if not MMR then return end
    local r = MMR()
    if tostring(url):sub(1, 8) == "content:" then
      r.setDataSource(APP.ctx, Uri.parse(tostring(url)))
    else
      local hdr = HashMap()
      hdr.put("User-Agent", APP.UA)
      r.setDataSource(tostring(url), hdr)
    end
    local bmpCls = APP.cls("android.graphics.Bitmap")
    local fmt = APP.cls("android.graphics.Bitmap$CompressFormat")

    local offsets = { 0, 3000, 6000 }
    for _, off in ipairs(offsets) do
      local us = (math.floor(posMs) + off) * 1000
      local bmp = nil
      pcall(function() bmp = r.getFrameAtTime(us, 3) end)
      if bmp then
        pcall(function()
          local w = bmp.getWidth()
          local h = bmp.getHeight()
          if w > 720 and w > 0 then
            local nh = math.floor(h * 720 / w)
            local small = bmpCls.createScaledBitmap(bmp, 720, nh, true)
            if small then bmp = small end
          end
        end)
        pcall(function()
          local bos = ByteArrayOutputStream()
          bmp.compress(fmt.JPEG, 70, bos)
          local bytes = bos.toByteArray()
          bos.close()
          local b64 = Base64.encodeToString(bytes, Base64.NO_WRAP)
          table.insert(out.frames, tostring(b64))
        end)
        pcall(function() bmp.recycle() end)
      end
    end
    pcall(function() r.release() end)
    out.ok = #out.frames > 0
  end)
  return out
end

local function buildBody(prompt, frames)
  local body = JSONObject()
  local parts = JSONArray()
  parts.put(JSONObject().put("text", prompt))
  if frames then
    for _, f in ipairs(frames) do
      local inl = JSONObject()
      inl.put("mimeType", "image/jpeg")
      inl.put("data", f)
      parts.put(JSONObject().put("inlineData", inl))
    end
  end
  local content = JSONObject()
  content.put("parts", parts)
  local contents = JSONArray()
  contents.put(content)
  body.put("contents", contents)
  local gen = JSONObject()
  gen.put("maxOutputTokens", 800)
  gen.put("temperature", 0.4)
  body.put("generationConfig", gen)
  return tostring(body.toString())
end

function SCR.describeBody(frames)
  local prompt = "These pictures are frames from a video the user is listening to, in order. "
    .. "Describe what is happening in the video in three to five short sentences. "
    .. "Say what is on screen, who or what is in it, and what is changing. "
    .. "Do not mention that these are still pictures."
  return buildBody(prompt, frames)
end

function SCR.translateBody(text, langName)
  local prompt = "Translate the text below into " .. tostring(langName)
    .. ". Return only the translation, written in " .. tostring(langName)
    .. ". Do not add notes, do not repeat the English, do not explain.\n\n"
    .. tostring(text)
  return buildBody(prompt, nil)
end

-- The smallest possible request, for the Test Gemini key button.
function SCR.testBody()
  return buildBody("Reply with one word: ready.", nil)
end

-- ============================================================
-- 10h. GEMINI: THE KEY, THE MODEL, AND THE REQUEST
-- ============================================================
SCR.GEMINI_BASE = "https://generativelanguage.googleapis.com/v1beta"
-- Used only when the model list cannot be read. Newest first.
-- Checked against Google's public model list on 1 January 2027:
-- 3.8-flash, 3.6-flash, 3.5-flash-lite, 2.5-flash and 2.0-flash
-- are all listed there. 3.7-flash and 1.5-flash are kept as extra
-- attempts; if they no longer exist the app simply moves on.
SCR.GEMINI_FALLBACKS = {
  "gemini-3.8-flash",
  "gemini-3.7-flash",
  "gemini-3.6-flash",
  "gemini-3.5-flash",
  "gemini-3.5-flash-lite",
  "gemini-2.5-flash",
  "gemini-2.0-flash",
  "gemini-1.5-flash",
  "gemini-flash-latest"
}

-- Names that exist but cannot describe a picture for us.
SCR.GEMINI_SKIP = {
  "embedding", "tts", "transcribe", "live", "image", "robotics",
  "computer-use", "nano-banana", "decision", "omni", "audio",
  "translate", "vision", "guard"
}

function SCR.geminiUsable(name)
  local low = tostring(name or ""):lower()
  if low == "" then return false end
  for _, bad in ipairs(SCR.GEMINI_SKIP) do
    if low:find(bad, 1, true) then return false end
  end
  return true
end

-- Newest looking first: a flash model beats anything else, then the
-- bigger version number, then the full model over the lite one.
function SCR.geminiBetter(a, b)
  local function score(name)
    local low = tostring(name):lower()
    local nums = {}
    for n in low:gmatch("%d+") do table.insert(nums, tonumber(n)) end
    return {
      flash = low:find("flash", 1, true) ~= nil,
      nums = nums,
      lite = low:find("lite", 1, true) ~= nil,
      preview = low:find("preview", 1, true) ~= nil
    }
  end
  local x, y = score(a), score(b)
  if x.flash ~= y.flash then return x.flash end
  for i = 1, math.max(#x.nums, #y.nums) do
    local p, q = x.nums[i] or 0, y.nums[i] or 0
    if p ~= q then return p > q end
  end
  if x.lite ~= y.lite then return not x.lite end
  if x.preview ~= y.preview then return not x.preview end
  return tostring(a) < tostring(b)
end

function SCR.sortModels(list)
  for i = 2, #list do
    local v = list[i]
    local j = i - 1
    while j >= 1 and SCR.geminiBetter(v, list[j]) do
      list[j + 1] = list[j]
      j = j - 1
    end
    list[j + 1] = v
  end
  return list
end

-- The key as it should be sent. A line break or a tab can never
-- be part of a key, so those are removed. A real space in the
-- middle means the paste is wrong, and that is said plainly.
function SCR.geminiKeyClean()
  local k = tostring(CFG.geminiKey or "")
  k = k:gsub("[\r\n\t]", "")
  k = k:gsub("^%s+", ""):gsub("%s+$", "")
  return k
end

function SCR.geminiKeyProblem()
  local k = SCR.geminiKeyClean()
  if k == "" then
    return "There is no Gemini API key yet. Open Settings, paste the key and press Save API key."
  end
  if k:find("%s") then
    return "The Gemini key has a space inside it, so it cannot be right. Copy the whole key again in one piece, then press Save API key."
  end
  return nil
end

-- Some keys are refused in the address and accepted in the
-- header, so both shapes are tried and the one that worked is
-- remembered.
function SCR.geminiShapes()
  if tostring(CFG.geminiKeyMode or "") == "header" then
    return { "header", "query" }
  end
  return { "query", "header" }
end

function SCR.geminiModelUrl(model, action, key, shape)
  local u = SCR.GEMINI_BASE .. "/models/" .. tostring(model)
  if action and action ~= "" then u = u .. ":" .. tostring(action) end
  if shape == "query" then u = u .. "?key=" .. NET.urlEncode(key) end
  return u
end

function SCR.geminiHeader(shape, key)
  if shape == "header" then return "x-goog-api-key", tostring(key) end
  return "", ""
end

-- One POST, in the remembered shape, with the other shape as the
-- fallback when the answer looks like a key problem.
function SCR.geminiPost(model, action, bodyText, key, onDone)
  local order = SCR.geminiShapes()
  local i = 0
  local function step()
    i = i + 1
    if i > #order then
      onDone(false, "", 0, order[#order], "no answer")
      return
    end
    local shape = order[i]
    local url = SCR.geminiModelUrl(model, action, key, shape)
    local hName, hValue = SCR.geminiHeader(shape, key)
    NET.postJsonAuthAsync(url, bodyText, hName, hValue, function(ok, resp, code, err)
      if ok then
        if tostring(CFG.geminiKeyMode or "") ~= shape then
          CFG.geminiKeyMode = shape
          CFG.save()
        end
        onDone(true, resp, code, shape, nil)
        return
      end
      if (code == 400 or code == 401 or code == 403) and i < #order then
        APP.log("gemini " .. shape .. " shape refused with " .. tostring(code) .. ", trying the other")
        step()
        return
      end
      onDone(false, resp, code, shape, err)
    end)
  end
  step()
end

-- Google's own words, shortened, plus the code. This is what
-- tells him whether it is the key, the quota, the model or a
-- blocked request.
function SCR.geminiError(resp, code)
  local msg = ""
  pcall(function()
    local root = NET.jObj(resp)
    local e = root and root.optJSONObject("error")
    if e then msg = NET.jStr(e, "message", "") end
  end)
  msg = tostring(msg or ""):gsub("%s+", " ")
  msg = msg:gsub("^%s+", ""):gsub("%s+$", "")
  if #msg > 180 then msg = msg:sub(1, 180) .. "..." end
  if msg == "" then
    if code == 429 then
      return "Gemini is busy, or the free quota is used up. Try again in a minute."
    end
    if not code or code == 0 then
      return "Gemini did not answer. Check the internet connection."
    end
    return "Gemini did not answer. Code " .. tostring(code) .. "."
  end
  return "Google said: " .. msg .. " Code " .. tostring(code) .. "."
end

function SCR.geminiText(resp)
  local out = ""
  pcall(function()
    local root = NET.jObj(resp)
    local cands = root and root.optJSONArray("candidates")
    if not cands or cands.length() == 0 then return end
    local c0 = cands.optJSONObject(0)
    local ct = c0 and c0.optJSONObject("content")
    local ps = ct and ct.optJSONArray("parts")
    if not ps then return end
    local buf = {}
    for i = 0, ps.length() - 1 do
      local p = ps.optJSONObject(i)
      if p then
        local t = tostring(p.optString("text", ""))
        if t ~= "" then table.insert(buf, t) end
      end
    end
    out = table.concat(buf, " ")
  end)
  return tostring(out):gsub("^%s+", ""):gsub("%s+$", "")
end

-- The model list is read from the API, so a renamed model does not
-- break the app. It is asked for in the remembered shape first,
-- then in the other one.
function SCR.fetchModels(key, onDone)
  local order = SCR.geminiShapes()
  local i = 0
  local lastErr = ""
  local function step()
    i = i + 1
    if i > #order then onDone(nil, lastErr) return end
    local shape = order[i]
    local url = SCR.GEMINI_BASE .. "/models"
    local hName, hValue = SCR.geminiHeader(shape, key)
    if shape == "query" then url = url .. "?key=" .. NET.urlEncode(key) end
    local function handle(ok, body, code, err)
      if not ok then
        APP.log("gemini models list failed in " .. shape .. " shape: code=" .. tostring(code))
        lastErr = SCR.geminiError(body, code)
        step()
        return
      end
      local root = NET.jObj(body)
      local arr = nil
      pcall(function() if root then arr = root.optJSONArray("models") end end)
      if not arr then
        lastErr = "The model list could not be read."
        step()
        return
      end
      local names = {}
      local seen = {}
      for j = 0, arr.length() - 1 do
        local m = nil
        pcall(function() m = arr.optJSONObject(j) end)
        if m then
          local name = NET.jStr(m, "name", ""):gsub("^models/", "")
          local supports = false
          pcall(function()
            local mth = m.optJSONArray("supportedGenerationMethods")
            if mth then
              for k = 0, mth.length() - 1 do
                if tostring(mth.optString(k, "")) == "generateContent" then supports = true end
              end
            end
          end)
          if supports and name ~= "" and SCR.geminiUsable(name) and not seen[name] then
            seen[name] = true
            table.insert(names, name)
          end
        end
      end
      if #names == 0 then
        lastErr = "Google did not list any model that can describe a picture."
        step()
        return
      end
      SCR.sortModels(names)
      APP.log("gemini models: " .. table.concat(names, ", "))
      onDone(names, nil)
    end
    if shape == "query" then
      NET.getAsync(url, handle)
    else
      NET.getHeaderAsync(url, hName, hValue, handle)
    end
  end
  step()
end

-- The model to try first when he has not chosen one.
function SCR.pickModel(key, onDone)
  SCR.fetchModels(key, function(list, err)
    if list and #list > 0 then onDone(list[1]) else onDone(nil) end
  end)
end

-- Try his chosen model first, then the newest the API lists, then
-- the known names. A 404 means the name is wrong, so the next one
-- is tried silently. Any other refusal is reported in Google's own
-- words and stops there.
function SCR.sendGemini(key, bodyText, onDone)
  local function go(model)
    local list = {}
    local function add(n)
      local name = tostring(n or "")
      if name == "" then return end
      for _, x in ipairs(list) do
        if x == name then return end
      end
      table.insert(list, name)
    end
    -- His own choice, then everything that answered last time, then
    -- the newest model Google lists, then the known names.
    add(tostring(CFG.geminiModel or ""))
    for name in tostring(CFG.geminiWorking or ""):gmatch("[^,]+") do add(name) end
    add(model)
    for _, f in ipairs(SCR.GEMINI_FALLBACKS) do add(f) end

    local lastMsg = ""
    local i = 0
    local function tryNext()
      i = i + 1
      if i > #list then
        onDone({ ok = false, msg = (lastMsg ~= "" and lastMsg) or "Gemini could not answer." })
        return
      end
      local name = list[i]
      SCR.geminiPost(name, "generateContent", bodyText, key,
        function(ok, resp, code, shape, err)
          if ok then
            local txt = SCR.geminiText(resp)
            if txt ~= "" then
              ST.geminiModel = name
              APP.log("gemini answered with " .. name .. " in " .. tostring(shape) .. " shape")
              onDone({ ok = true, text = txt, model = name })
              return
            end
            lastMsg = "Gemini answered but said nothing."
            tryNext()
            return
          end
          APP.log("gemini model " .. name .. " failed: code=" .. tostring(code))
          if code == 404 then
            tryNext()
            return
          end
          onDone({ ok = false, msg = SCR.geminiError(resp, code) })
        end)
    end
    tryNext()
  end

  -- If a model is already known to answer, go straight there and
  -- save the extra list call.
  if tostring(CFG.geminiWorking or "") ~= "" or tostring(CFG.geminiModel or "") ~= "" then
    go(nil)
    return
  end
  SCR.pickModel(key, go)
end

-- ============================================================
-- 10i. WHICH MODELS ACTUALLY ANSWER
-- ============================================================
-- One tiny request per flash model, one after another so nothing
-- is flooded and the screen stays free. The verdict is spoken, and
-- the models that answered are saved so Describe goes to one of
-- them first from then on.
function SCR.sendOneTest(key, name, onDone)
  local done = false
  SCR.geminiPost(name, "generateContent", SCR.testBody(), key, function(ok, resp, code)
    if done then return end
    done = true
    onDone(ok == true and SCR.geminiText(resp) ~= "")
  end)
end

function SCR.finishModelTest(good, bad, ids)
  ST.modelTesting = false
  CFG.geminiWorking = table.concat(good, ",")
  CFG.save()
  SCR.refreshModelLabel(ids)

  local parts = {}
  if #good > 0 then
    parts[#parts + 1] = tostring(#good) .. (#good == 1 and " model answered." or " models answered.")
    parts[#parts + 1] = table.concat(good, ", ") .. (#good == 1 and " works." or " work.")
  else
    parts[#parts + 1] = "No model answered."
  end
  if #bad > 0 then
    parts[#parts + 1] = table.concat(bad, ", ") .. " failed."
  end
  local using = ""
  local chosen = tostring(CFG.geminiModel or "")
  for _, n in ipairs(good) do
    if n == chosen then using = n end
  end
  if using == "" and #good > 0 then using = good[1] end
  if using ~= "" then
    parts[#parts + 1] = "Using " .. using .. "."
  end
  UI.speak(table.concat(parts, " "), true)
end

function SCR.testModels(ids)
  local prob = SCR.geminiKeyProblem()
  if prob then
    UI.speak(prob, true)
    return
  end
  if ST.modelTesting then
    UI.speak("The models are still being checked. Please wait.", true)
    return
  end
  local key = SCR.geminiKeyClean()
  ST.modelTesting = true
  UI.speak("Checking which Gemini models answer. Please wait.", true)

  SCR.fetchModels(key, function(list, err)
    if not list or #list == 0 then
      ST.modelTesting = false
      UI.speak(err or "The model list could not be read.", true)
      return
    end
    local cands = {}
    for _, name in ipairs(list) do
      if tostring(name):lower():find("flash", 1, true) then
        table.insert(cands, name)
      end
      if #cands >= 6 then break end
    end
    if #cands == 0 then
      ST.modelTesting = false
      UI.speak("Google did not list any flash model. Describe will still try the known names.", true)
      return
    end
    local good, bad = {}, {}
    local i = 0
    local function nextOne()
      i = i + 1
      if i > #cands then
        pcall(SCR.finishModelTest, good, bad, ids)
        return
      end
      local name = cands[i]
      SCR.sendOneTest(key, name, function(ok)
        if ok then table.insert(good, name) else table.insert(bad, name) end
        nextOne()
      end)
    end
    nextOne()
  end)
end
-- ============================================================
-- 11. START UP AND ANDROID CALLBACKS
-- ============================================================
-- Used only if the home screen itself could not be built. No
-- dialog here: a plain view, a spoken line and a console line.
function SCR.fallbackScreen(msg)
  APP.log("fallback screen: " .. tostring(msg))
  pcall(function()
    if activity and activity.setContentView then
      local tv = TextView(APP.ctx)
      tv.setText(tostring(msg))
      tv.setTextSize(18)
      tv.setFocusable(true)
      tv.setContentDescription(tostring(msg))
      activity.setContentView(tv)
    end
  end)
  UI.speak(tostring(msg), true)
end

function SCR.boot(tries)
  -- The retry loop must never rebuild the app after an exit.
  if UI.closed() then
    APP.log("boot ignored: the app is closing")
    return
  end
  tries = tries or 0
  APP.ctx = activity or service or APP.ctx
  if not APP.ctx then
    if tries < 25 then
      if tries == 0 then pcall(function() APP.log("waiting for activity or service") end) end
      UI.later(400, function() SCR.boot(tries + 1) end)
    else
      pcall(function() APP.log("No activity and no service. Cannot build the app.") end)
    end
    return
  end

  pcall(function() APP.log("Online High Quality Music Player Center " .. APP.VER .. " build " .. tostring(APP.BUILD) .. " starting") end)

  pcall(CFG.init)
  -- No permission is asked for here, so the home screen opens with
  -- nothing to dismiss.
  pcall(function() AUDIO.initTtsEngine(nil, nil) end)
  pcall(function() PLY.registerCmdReceiver() end)

  APP.log("boot: opening the home screen")
  local ok, err = pcall(SCR.home)
  if ok then
    pcall(AUDIO.welcome)
    -- The update check never blocks the home screen: it starts a
    -- moment later and says nothing at all unless there is news.
    UI.later(1500, function() pcall(SCR.checkUpdate) end)
  else
    local msg = "The home screen could not be built. " .. tostring(err)
    SCR.fallbackScreen(msg)
  end
end

-- Voice input that came back through the system dialog.
function onActivityResult(requestCode, resultCode, data)
  if UI.closed() then return end
  pcall(function()
    local rc = tonumber(requestCode)

    -- A video file was picked from storage.
    if rc == APP.REQ_VIDEO then
      if tonumber(resultCode) ~= -1 then
        UI.speak("No video chosen.", true)
        return
      end
      local uri = nil
      pcall(function() uri = data.getData() end)
      if not uri then
        UI.speak("No video chosen.", true)
        return
      end
      pcall(function()
        activity.getContentResolver().takePersistableUriPermission(uri, 1)
      end)
      SCR.playPickedVideo(uri)
      return
    end

    if rc ~= APP.REQ_VOICE then return end
    if tonumber(resultCode) ~= -1 then
      UI.speak("Voice search cancelled.", true)
      return
    end
    local list = data.getStringArrayListExtra(
      APP.cls("android.speech.RecognizerIntent").EXTRA_RESULTS)
    if list and list.size() > 0 then
      local text = tostring(list.get(0))
      UI.speak("You said " .. text, true)
      if ST.screen == "online" and ST.ids and ST.ids.ed_q then
        pcall(function() ST.ids.ed_q.setText(text) end)
        SCR.doSearch(ST.ids, ST.ids.ed_q)
      end
    else
      UI.speak("I did not catch that.", true)
    end
  end)
end

-- Notification buttons, when they come back into the app.
function onNewIntent(intent)
  if UI.closed() then return end
  pcall(function()
    if not intent then return end
    local a = tostring(intent.getAction() or "")
    if a == "OHQMPC_TOGGLE" then PLY.toggle()
    elseif a == "OHQMPC_NEXT" then PLY.next()
    elseif a == "OHQMPC_PREV" then PLY.prev()
    elseif a == "OHQMPC_STOP" then PLY.stop() end
  end)
end

-- Closing the app from Recents destroys the activity, and this is
-- where playback stops and the notification goes away with it.
function onDestroy()
  ST.isShuttingDown = true
  pcall(PLY.shutdown)
end

-- Go.
SCR.boot()

end, function(e)
  local msg = tostring(e)
  local tb = ""
  pcall(function() tb = debug.traceback("", 2) end)
  return msg .. "\n" .. tb
end)

if not okRun then
  -- No print and no toast: APP.log() opens a dialog in AndroLua+.
  -- Say one short sentence and put the detail in the log file.
  pcall(function() APP.log("FAILED: " .. tostring(errRun)) end)
  pcall(function()
    if ST and ST.ttsObj and ST.ttsReady then
      ST.ttsObj.speak("The music player could not start.",
        TextToSpeech.QUEUE_FLUSH, nil, "ohqmpc_fail")
    end
  end)
  pcall(function()
    if activity and activity.setContentView then
      local tv = TextView(activity)
      tv.setText("The music player could not start.")
      tv.setTextSize(18)
      tv.setFocusable(true)
      tv.setContentDescription("The music player could not start.")
      activity.setContentView(tv)
    end
  end)
end

-- END OF FILE
