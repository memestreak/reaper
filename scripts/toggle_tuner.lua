-- toggle_tuner.lua
--
-- Find the first effect named "ReaTune" or "tuner" (case-insensitive) and
-- toggle its state.

-- Lowercase names to look for. Either the name shown in the FX chain
-- (which changes when you rename an instance) or the original plugin
-- name can match.
TUNER_FX_NAMES = { "reatune", "tuner" }
MESSAGE_BOX_OK = 0

-- This script keeps running in the background while the tuner window is
-- open. Launching it again ends that background instance without asking,
-- instead of REAPER's "script is already running" prompt.
ACTION_OPTION_TERMINATE_EXISTING = 1
if reaper.set_action_options then  -- REAPER 7.03+
  reaper.set_action_options(ACTION_OPTION_TERMINATE_EXISTING)
end

-- TrackFX_Show showFlag values:
--   2 = hide floating window
--   3 = show floating window
SHOW_FLAG_HIDE_FLOATING = 2
SHOW_FLAG_SHOW_FLOATING = 3

-- True when name contains any of TUNER_FX_NAMES, ignoring case.
function NameMatches(name)
  local lower_name = (name or ""):lower()
  for _, wanted in ipairs(TUNER_FX_NAMES) do
    if lower_name:find(wanted, 1, true) then  -- plain substring match
      return true
    end
  end
  return false
end

-- Get the track and effect index of the first tuner found.
-- returns: boolean retval, MediaTrack media_track, integer fx_index
function FindFirstTuner()
  local ACTIVE_PROJECT = 0  -- 0 == active project

  for track_index = 0, reaper.CountTracks(ACTIVE_PROJECT) - 1 do
    local track = reaper.GetTrack(ACTIVE_PROJECT, track_index)

    for fx_index = 0, reaper.TrackFX_GetCount(track) - 1 do
      -- Name shown in the FX chain, including any rename.
      local _, shown_name = reaper.TrackFX_GetFXName(track, fx_index)
      -- Original plugin name, unaffected by renames.
      local _, plugin_name =
        reaper.TrackFX_GetNamedConfigParm(track, fx_index, "fx_name")

      if NameMatches(shown_name) or NameMatches(plugin_name) then
        return true, track, fx_index
      end
    end
  end

  return false, nil, 0  -- Not found
end

local retval, media_track, fx_index = FindFirstTuner()

-- Runs every UI cycle until the tuner's floating window is gone (closed with
-- Esc or the close button), then bypasses the tuner.
function DisableWhenClosed()
  if reaper.TrackFX_GetFloatingWindow(media_track, fx_index) then
    reaper.defer(DisableWhenClosed)
  else
    reaper.TrackFX_SetEnabled(media_track, fx_index, false)
  end
end

if retval then
  -- TrackFX_GetEnabled returns true when the FX is enabled (not bypassed).
  local is_enabled = reaper.TrackFX_GetEnabled(media_track, fx_index)
  local enable = not is_enabled
  reaper.TrackFX_SetEnabled(media_track, fx_index, enable)

  -- Pop out the floating window when enabling, hide it when bypassing.
  local show_flag = enable and SHOW_FLAG_SHOW_FLOATING
                           or SHOW_FLAG_HIDE_FLOATING
  reaper.TrackFX_Show(media_track, fx_index, show_flag)

  if enable then
    DisableWhenClosed()
  end

  reaper.UpdateArrange()
else
  local wanted = table.concat(TUNER_FX_NAMES, " or ")
  reaper.ShowMessageBox("Not found: " .. wanted, "Not found",
                        MESSAGE_BOX_OK)
end

