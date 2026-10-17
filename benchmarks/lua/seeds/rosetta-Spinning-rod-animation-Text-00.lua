STRING_ANIMATION_PIPE = 0;
STRING_ANIMATION_DOTS = 1;
STRING_ANIMATION_STAR_DOTS = 2;
STRING_ANIMATION_CLOCK = 3;
STRING_ANIMATION_ARROW = 4;
STRING_ANIMATION_BIRD = 5;
STRING_ANIMATION_FLOWER = 6;
STRING_ANIMATION_ECLIPSE = 7;
local CFG_STRING_ANIMATION_DEFAULT_DELAY = 1 / 8;
local MAP_TIME_ANIMATIONS = {
	[ STRING_ANIMATION_DOTS ]			= { anim = { '.', '..', '...' };																																			reversible = true;		delay = 1 / 3;		count = -1;		};
	[ STRING_ANIMATION_PIPE ]			= { anim = { '|', '/', '─', '\\' };																																			reversible = false;		delay = 1 / 3;		count = -1;		};
	[ STRING_ANIMATION_STAR_DOTS ]		= { anim = { '⁎', '⁑', '⁂' };																																				reversible = true;		delay = 1 / 8;		count = -1;		};
	[ STRING_ANIMATION_CLOCK ]			= { anim = { '🕛', '🕧', '🕐', '🕜', '🕑', '🕝', '🕒', '🕞', '🕓', '🕟', '🕔', '🕠', '🕕', '🕖', '🕗', '🕘', '🕙', '🕚', '🕡', '🕢', '🕣', '🕤', '🕥', '🕦' };		reversible = false;		delay = 1 / 8;		count = -1;		};
	[ STRING_ANIMATION_ARROW ]			= { anim = { '⬍', '⬈', '➞', '⬊', '⬍', '⬋', '⬅', '⬉' };																													reversible = false;		delay = 1 / 8;		count = -1;		};
	[ STRING_ANIMATION_BIRD ]			= { anim = { '︷', '︵', '︹', '︺', '︶', '︸' };																															reversible = true;		delay = 1 / 8;		count = -1;		};
	[ STRING_ANIMATION_FLOWER ]			= { anim = { '☘', '❀', '❁' };																																				reversible = true;		delay = 1 / 8;		count = -1;		};
	[ STRING_ANIMATION_ECLIPSE ]		= { anim = { '🌑', '🌒', '🌓', '🌔', '🌕', '🌖', '🌗', '🌘' };																																				reversible = false;		delay = 1 / 8;		count = -1;		};
};
MAP_TIME_ANIMATIONS.default = MAP_TIME_ANIMATIONS[ STRING_ANIMATION_DOTS ];
string.__anim_data = {
	-- Runtime animation data
	runtime = {
		-- Cooldown management - we only need time started and duration; from which we can calculate everything else. Another option for this simple system is to simply set the expiry.
		cooldowns = {
			-- default = { started = -1, duration = 0 }

			-- Expiry only variant... So the time which the cooldown expires goes here.
			default = 0;
		};

		-- The current index for a set id... IE: Which character we are currently showing.
		index = {
			default = 1;
		};

		-- The current direction of travel for the animation ( moving forward through animation = 1, or moving backwards = -1 ).
		dir = {
			default = 1;
		};

		-- Whether or not the animation is paused.
		paused = {
			default = false;
		};
	}
};
string.__anim_data = {
	-- Runtime animation data
	runtime = {
		-- Cooldown management - we only need time started and duration; from which we can calculate everything else. Another option for this simple system is to simply set the expiry.
		cooldowns = {
			-- default = { started = -1, duration = 0 }

			-- Expiry only variant... So the time which the cooldown expires goes here.
			default = 0;
		};

		-- The current index for a set id... IE: Which character we are currently showing.
		index = {
			default = 1;
		};

		-- The current direction of travel for the animation ( moving forward through animation = 1, or moving backwards = -1 ).
		dir = {
			default = 1;
		};

		-- Whether or not the animation is paused.
		paused = {
			default = false;
		};
	}
};
function string.PauseTextAnimation( _type, _cycle_delay, _id )
	string.SetTextAnimationPauseState( _type, _id, true );
end
function string.UnPauseTextAnimation( _type, _cycle_delay, _id )
	string.SetTextAnimationPauseState( _type, _id, false );
end
	local _data = string.__anim_data.runtime;
	local _cooldowns = _data.cooldowns;
	local _cooldown = _cooldowns[ _id or 'default' ] or -1;
	local _time = os.clock( );
