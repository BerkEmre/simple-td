extends Node

## Manages AdMob initialization, UMP consent, interstitial ads, and rewarded ads.
## Replace the test Ad Unit IDs below with your production iOS Ad Unit IDs before release.

const IOS_INTERSTITIAL_AD_UNIT_ID := "ca-app-pub-3940256099942544/4411468910"
const IOS_REWARDED_AD_UNIT_ID := "ca-app-pub-3940256099942544/1712485313"

signal interstitial_ready_changed(is_ready: bool)
signal rewarded_ready_changed(is_ready: bool)

var _is_initialized := false
var _interstitial_ad: InterstitialAd = null
var _interstitial_loader: InterstitialAdLoader = null
var _is_loading_interstitial := false

var _rewarded_ad: RewardedAd = null
var _rewarded_loader: RewardedAdLoader = null
var _is_loading_rewarded := false


func _ready() -> void:
	if not _is_mobile_ios():
		return
	_interstitial_loader = InterstitialAdLoader.new()
	_rewarded_loader = RewardedAdLoader.new()
	_request_user_consent()


func _is_mobile_ios() -> bool:
	return OS.get_name() == "iOS"


func is_interstitial_ready() -> bool:
	return _interstitial_ad != null


func is_rewarded_ready() -> bool:
	return _rewarded_ad != null


func _request_user_consent() -> void:
	var params := ConsentRequestParameters.new()
	var on_update_listener := OnConsentInfoUpdateListener.new()
	on_update_listener.on_consent_info_update_success = func() -> void:
		if ConsentInformation.is_consent_form_available():
			_load_and_show_consent_form()
		else:
			_initialize_ads()
	on_update_listener.on_consent_info_update_failure = func(_error: FormError) -> void:
		_initialize_ads()
	ConsentInformation.request_consent_info_update(params, on_update_listener)


func _load_and_show_consent_form() -> void:
	var on_dismissed_listener := OnConsentFormDismissedListener.new()
	on_dismissed_listener.on_consent_form_dismissed = func(_error: FormError) -> void:
		_initialize_ads()
	ConsentForm.load_and_show_consent_form_if_required(on_dismissed_listener)


func _initialize_ads() -> void:
	if _is_initialized:
		return
	var on_init_listener := OnInitializationCompleteListener.new()
	on_init_listener.on_initialization_complete = func(_status: InitializationStatus) -> void:
		_is_initialized = true
		MobileAds.set_ios_app_pause_on_background(true)
		load_interstitial()
		load_rewarded()

	var request_config := RequestConfiguration.new()
	MobileAds.set_request_configuration(request_config)
	MobileAds.initialize(on_init_listener)


func load_interstitial() -> void:
	if not _is_mobile_ios() or not _is_initialized:
		return
	if _interstitial_ad != null or _is_loading_interstitial:
		return

	_is_loading_interstitial = true
	var callback := InterstitialAdLoadCallback.new()
	callback.on_ad_loaded = func(ad: InterstitialAd) -> void:
		_is_loading_interstitial = false
		_interstitial_ad = ad
		interstitial_ready_changed.emit(true)
	callback.on_ad_failed_to_load = func(_error: LoadAdError) -> void:
		_is_loading_interstitial = false
		_interstitial_ad = null
		interstitial_ready_changed.emit(false)

	_interstitial_loader.load(IOS_INTERSTITIAL_AD_UNIT_ID, AdRequest.new(), callback)


func show_interstitial(on_finished: Callable) -> void:
	if _interstitial_ad == null:
		load_interstitial()
		if on_finished.is_valid():
			on_finished.call()
		return

	var ad := _interstitial_ad
	_interstitial_ad = null
	interstitial_ready_changed.emit(false)

	var callbacks := FullScreenContentCallback.new()
	callbacks.on_ad_dismissed_full_screen_content = func() -> void:
		ad.destroy()
		load_interstitial()
		if on_finished.is_valid():
			on_finished.call()
	callbacks.on_ad_failed_to_show_full_screen_content = func(_error: AdError) -> void:
		ad.destroy()
		load_interstitial()
		if on_finished.is_valid():
			on_finished.call()

	ad.full_screen_content_callback = callbacks
	ad.show()


func load_rewarded() -> void:
	if not _is_mobile_ios() or not _is_initialized:
		return
	if _rewarded_ad != null or _is_loading_rewarded:
		return

	_is_loading_rewarded = true
	var callback := RewardedAdLoadCallback.new()
	callback.on_ad_loaded = func(ad: RewardedAd) -> void:
		_is_loading_rewarded = false
		_rewarded_ad = ad
		rewarded_ready_changed.emit(true)
	callback.on_ad_failed_to_load = func(_error: LoadAdError) -> void:
		_is_loading_rewarded = false
		_rewarded_ad = null
		rewarded_ready_changed.emit(false)

	_rewarded_loader.load(IOS_REWARDED_AD_UNIT_ID, AdRequest.new(), callback)


func show_rewarded(on_rewarded: Callable, on_not_rewarded: Callable = Callable()) -> void:
	if _rewarded_ad == null:
		load_rewarded()
		if on_not_rewarded.is_valid():
			on_not_rewarded.call()
		return

	var ad := _rewarded_ad
	_rewarded_ad = null
	rewarded_ready_changed.emit(false)

	var earned_reward := false

	var callbacks := FullScreenContentCallback.new()
	callbacks.on_ad_dismissed_full_screen_content = func() -> void:
		ad.destroy()
		load_rewarded()
		if earned_reward:
			if on_rewarded.is_valid():
				on_rewarded.call()
		else:
			if on_not_rewarded.is_valid():
				on_not_rewarded.call()
	callbacks.on_ad_failed_to_show_full_screen_content = func(_error: AdError) -> void:
		ad.destroy()
		load_rewarded()
		if on_not_rewarded.is_valid():
			on_not_rewarded.call()

	ad.full_screen_content_callback = callbacks

	var reward_listener := OnUserEarnedRewardListener.new()
	reward_listener.on_user_earned_reward = func(_rewarded_item: RewardedItem) -> void:
		earned_reward = true

	ad.show(reward_listener)
