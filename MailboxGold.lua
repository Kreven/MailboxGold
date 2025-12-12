--[[

	The MIT License (MIT)

	Copyright (c) 2025 KrevenRess

	Permission is hereby granted, free of charge, to any person obtaining a copy
	of this software and associated documentation files (the "Software"), to deal
	in the Software without restriction, including without limitation the rights
	to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
	copies of the Software, and to permit persons to whom the Software is
	furnished to do so, subject to the following conditions:

	The above copyright notice and this permission notice shall be included in all
	copies or substantial portions of the Software.

	THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
	IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
	FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
	AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
	LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
	OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
	SOFTWARE.

--]]

local addonName = "MailboxGold"
local frame = CreateFrame("Frame", addonName .. "Frame", UIParent)
frame:RegisterEvent("MAIL_SHOW")
frame:RegisterEvent("MAIL_INBOX_UPDATE")
frame:RegisterEvent("MAIL_CLOSED")

local goldFrame = CreateFrame("Button", "MailboxGoldTab", MailFrame, "CharacterFrameTabButtonTemplate")
goldFrame:EnableMouse(true)
goldFrame:RegisterForClicks("LeftButtonUp")
goldFrame:SetPoint("BOTTOMRIGHT", MailFrame, "BOTTOMRIGHT", 6, -30)
goldFrame:Hide()

goldFrame:GetFontString():SetFontObject("GameFontNormalSmall")
goldFrame:GetFontString():SetTextColor(1, 1, 1)

local isCollecting = false

local function CollectNextGold()
    if not isCollecting then return end
    
    local numItems = GetInboxNumItems()
    for i = 1, numItems do
        local _, _, _, _, money = GetInboxHeaderInfo(i)
        if money and money > 0 then
            TakeInboxMoney(i)
            -- We stop here and wait for MAIL_INBOX_UPDATE to process the next one
            -- This prevents "You are doing that too fast" errors
            return
        end
    end
    
    isCollecting = false
end

goldFrame:SetScript("OnClick", function(self)
    if isCollecting then
        isCollecting = false
    else
        isCollecting = true
        CollectNextGold()
    end
end)

goldFrame:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(isCollecting and "Collecting..." or "Click to collect all gold")
    GameTooltip:Show()
end)

goldFrame:SetScript("OnLeave", function(self)
    GameTooltip:Hide()
end)

local function UpdateMailboxGold()
    if not MailFrame:IsVisible() then return end

    -- Calculate total gold in inbox
    local numItems = GetInboxNumItems()
    local totalMoney = 0
    
    for i = 1, numItems do
        local _, _, _, _, money = GetInboxHeaderInfo(i)
        if money and money > 0 then
            totalMoney = totalMoney + money
        end
    end

    -- Display the gold amount
    if totalMoney > 0 then
        goldFrame:SetText(GetCoinTextureString(totalMoney))
        
        PanelTemplates_TabResize(goldFrame, 10)
        PanelTemplates_DeselectTab(goldFrame)
        
        goldFrame:Show()
    else
        goldFrame:Hide()
        isCollecting = false
    end
end

frame:SetScript("OnEvent", function(self, event, ...)
    if event == "MAIL_SHOW" then
        isCollecting = false
        UpdateMailboxGold()
    elseif event == "MAIL_INBOX_UPDATE" then
        UpdateMailboxGold()
        if isCollecting then
            CollectNextGold()
        end
    elseif event == "MAIL_CLOSED" then
        isCollecting = false
        goldFrame:Hide()
    end
end)
