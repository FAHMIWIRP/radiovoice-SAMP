/* IND : Script dibuat oleh fahmiwirp, berisi tentang penggunaan radio voice untuk server berbasis voice only. dilarang kerass !!! untuk diperjualbelikan*/
/* Sebelum menggunakan nya, server anda wajib memiliki script voice dari CyberMor SampVoice. berikut link download nya : https://github.com/CyberMor/sampvoice*/
/* Untuk Order Jasa Script, Textdraw, Create Server dan lain lain, kunjungi halaman web di sampstore.my.id*/
#include <sampvoice>

#define KEY_VOICE 0x42
#define VOICE_RADIUS 15.0

// ===== VARIABLE DATA, PASTE PALING ATAS AJA SETELAH BARISAN INCLUDE=====
new SV_SLSTREAM:gProxStream[MAX_PLAYERS];
new SV_GSTREAM:gRadioStream[1000];

new bool:RadioOn[MAX_PLAYERS];
new RadioFreq[MAX_PLAYERS];
new SV_GSTREAM:PlayerRadioStream[MAX_PLAYERS];

public OnGameModeInit()
{
    SvInit(48000);
    SvDebug(true);
    return 1;
}

public OnPlayerConnect(playerid)
{
    RadioOn[playerid] = false;
    RadioFreq[playerid] = 0;
    PlayerRadioStream[playerid] = SV_NULL;

    gProxStream[playerid] = SvCreateSLStreamAtPlayer(
        VOICE_RADIUS, playerid, 0xFFFFFFFF, "Proximity"
    );

    SvAttachListenerToStream(gProxStream[playerid], playerid);
    SvAddKey(playerid, KEY_VOICE);
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    SvRemoveAllKeys(playerid);

    if(PlayerRadioStream[playerid] != SV_NULL)
        SvDetachListenerFromStream(PlayerRadioStream[playerid], playerid);

    return 1;
}

// ===== VOICE TOMBOL [B] =====
public SV_VOID:OnPlayerActivationKeyPress(SV_UINT:playerid, SV_UINT:keyid)
{
    if(keyid != KEY_VOICE) return;

    SvAttachSpeakerToStream(gProxStream[playerid], playerid);
    SvStartRecord(playerid);

    // radio
    if(RadioOn[playerid] && RadioFreq[playerid] != 0)
    {
        SvAttachSpeakerToStream(
            gRadioStream[RadioFreq[playerid]],
            playerid
        );
    }
}

public SV_VOID:OnPlayerActivationKeyRelease(SV_UINT:playerid, SV_UINT:keyid)
{
    if(keyid != KEY_VOICE) return;

    SvDetachSpeakerFromStream(gProxStream[playerid], playerid);
    SvStopRecord(playerid);

    if(RadioOn[playerid] && RadioFreq[playerid] != 0)
    {
        SvDetachSpeakerFromStream(
            gRadioStream[RadioFreq[playerid]],
            playerid
        );
    }
}

// ===== COMMANDS =====
CMD:setfreq(playerid, params[])
{
    if(!RadioOn[playerid])
        return GameTextForPlayer(
            playerid,
            "~r~WT OFF~n~~w~Nyalakan WT dulu",
            3000,
            6
        );

    new freq;
    if(sscanf(params, "d", freq))
        return SendClientMessage(playerid, -1, "SYNTAX: /setfreq [frequency]");

    // detach dari frekuensi lama
    if(PlayerRadioStream[playerid] != SV_NULL)
    {
        SvDetachListenerFromStream(PlayerRadioStream[playerid], playerid);
        PlayerRadioStream[playerid] = SV_NULL;
    }

    if(freq == 0)
    {
        RadioFreq[playerid] = 0;
        SendClientMessage(playerid, -1, "Radio dimatikan (frekuensi 0).");
        return 1;
    }

    if(freq < 0 || freq >= 1000)
        return SendClientMessage(playerid, -1, "Frequency tidak valid.");

    RadioFreq[playerid] = freq;

    if(gRadioStream[freq] == SV_NULL)
        gRadioStream[freq] = SvCreateGStream(0x00FF00FF, "Radio");

    SvAttachListenerToStream(gRadioStream[freq], playerid);
    PlayerRadioStream[playerid] = gRadioStream[freq];

    new msg[64];
    format(msg, sizeof msg, "Radio frequency diset ke %d.", freq);
    SendClientMessage(playerid, -1, msg);
    return 1;
}


CMD:togwt(playerid)
{
    RadioOn[playerid] = !RadioOn[playerid];

    if(RadioOn[playerid])
        GameTextForPlayer(playerid, "~g~WALKIE TALKIE~n~~w~ON", 3000, 6);
    else
        GameTextForPlayer(playerid, "~r~WALKIE TALKIE~n~~w~OFF", 3000, 6);

    return 1;
}

public OnPlayerKeyStateChange(playerid, newkeys, oldkeys)
{
    if((newkeys & KEY_NO) && !(oldkeys & KEY_NO))
    {
        RadioOn[playerid] = !RadioOn[playerid];

        if(RadioOn[playerid])
            GameTextForPlayer(playerid, "~g~WALKIE TALKIE~n~~w~ON", 3000, 6);
        else
            GameTextForPlayer(playerid, "~r~WALKIE TALKIE~n~~w~OFF", 3000, 6);
    }
    return 1;
}
