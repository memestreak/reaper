-- eminor_zoom_to_items_or_time_selection.lua
--
-- Zooms the arrange view horizontally to fit what you are working on:
--
--   * If any media items are selected, fit all of them (from the start
--     of the earliest to the end of the latest).
--   * Otherwise, if there is a time selection, fit the time selection.
--   * If there is neither, do nothing.
--
-- Selected items win over a time selection because a time selection
-- tends to linger (it doubles as the loop range when loop points are
-- linked to it), while an item selection is usually what you just
-- clicked. This matches escape_or_zoom_out.lua, which treats the
-- object selection as the outer layer and clears it first.
--
-- Only the horizontal zoom and scroll change. Track heights and the
-- vertical scroll position are left alone.

local ACTIVE_PROJECT = 0  -- 0 == active project

-- Fraction of the fitted range added as empty space on each side, so
-- item edges do not sit flush against the window edges.
local MARGIN_FRACTION = 0.03

-- Returns the start and end of the time selection, or nil if there is
-- none.
function GetTimeSelection()
  local start_pos, end_pos = reaper.GetSet_LoopTimeRange(
      false,    -- isSet
      false,    -- isLoop: false == time selection, not loop points
      0,        -- startOut. NA for get.
      0,        -- endOut. NA for get.
      false)    -- allowautoseek. NA for get.

  if start_pos == end_pos then
    return nil
  end

  return start_pos, end_pos
end

-- Returns the earliest start and latest end across all selected items,
-- or nil if no items are selected.
function GetSelectedItemsRange()
  local item_count = reaper.CountSelectedMediaItems(ACTIVE_PROJECT)
  if item_count == 0 then
    return nil
  end

  local range_start = math.huge
  local range_end = -math.huge

  for item_index = 0, item_count - 1 do
    local item = reaper.GetSelectedMediaItem(ACTIVE_PROJECT, item_index)
    local item_start = reaper.GetMediaItemInfo_Value(item, "D_POSITION")
    local item_end = item_start + reaper.GetMediaItemInfo_Value(item, "D_LENGTH")

    range_start = math.min(range_start, item_start)
    range_end = math.max(range_end, item_end)
  end

  return range_start, range_end
end

-- Sets the arrange view to show start_pos..end_pos plus a margin on each
-- side. The view never starts before the project start (time 0).
function ZoomArrangeTo(start_pos, end_pos)
  local margin = (end_pos - start_pos) * MARGIN_FRACTION
  local view_start = math.max(0, start_pos - margin)
  local view_end = end_pos + margin

  reaper.GetSet_ArrangeView2(
      ACTIVE_PROJECT,
      true,     -- isSet
      0,        -- screen_x_start: 0 with screen_x_end 0 == whole arrange width
      0,        -- screen_x_end
      view_start,
      view_end)
end

local start_pos, end_pos = GetSelectedItemsRange()
if not start_pos then
  start_pos, end_pos = GetTimeSelection()
end

if start_pos then
  ZoomArrangeTo(start_pos, end_pos)
  reaper.UpdateArrange()
end

-- Zooming is a view change, not an edit, so tell REAPER not to add an
-- undo point.
reaper.defer(function() end)
