# The i18n APEX holds libandroidicu.so, which libdroidmedia.so (camera) needs
# Android's video recorder loads libmediaformatshaper.so from the media APEX
export HYBRIS_LD_LIBRARY_PATH=/system/lib64:/apex/com.android.vndk.v34/lib64:/vendor/lib64/hw:/apex/com.android.i18n/lib64:/apex/com.android.media/lib64
