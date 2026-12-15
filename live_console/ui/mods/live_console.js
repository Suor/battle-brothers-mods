"use strict";

// Polls live.py's one-shot servers for a command, runs it, posts the result back:
// one on localhost and one on p1 behind Tailscale Funnel, which serves only the machine live.py --client names.
var LiveConsole = function ()
{
    this.mSQHandle = null;
    this.mTimeout = 10000;
    this.mClient = this.clientId();
    this.poll("http://127.0.0.1:7779", 500, 10000);
    this.poll("https://suor-p1.tail709420.ts.net:10000", 1000, 10000);
};

LiveConsole.prototype.onConnection = function (_handle)
{
    var self = this;
    this.mSQHandle = _handle;
    SQ.call(_handle, "clientId", this.mClient, function (_id) { self.mClient = self.keepClientId(_id); });
};

LiveConsole.prototype.onDisconnection = function ()
{
    this.mSQHandle = null;
};

// The id to poll with until Squirrel gives the one it keeps: a cookie lost when the game is killed mid-write
LiveConsole.prototype.clientId = function ()
{
    var m = /(?:^|; )live_console_client=(\w+)/.exec(document.cookie);
    var id = "";
    if (m)
        id = m[1];
    else
    {
        var bytes = new Uint8Array(8);
        window.crypto.getRandomValues(bytes);
        for (var i = 0; i < bytes.length; i++) id += (bytes[i] + 0x100).toString(16).slice(1);
    }
    return this.keepClientId(id);
};

LiveConsole.prototype.keepClientId = function (_id)
{
    // An expiry past 2038 drops the cookie, so a 3-year one is renewed on every start
    document.cookie = "live_console_client=" + _id + "; max-age=99999999";
    return _id;
};

LiveConsole.prototype.request = function (_method, _url, _body, _done)
{
    var x = new XMLHttpRequest(), finished = false, timer;
    var finish = function ()
    {
        if (finished) return;
        finished = true;
        clearTimeout(timer);
        _done(x.status, x.responseText);
    };
    timer = setTimeout(function () { x.abort(); finish(); }, this.mTimeout);
    x.onreadystatechange = function () { if (x.readyState == 4) finish(); };
    x.open(_method, _url);
    x.send(_body);
};

// _idleDelay: live.py is up with no command for us; with no live.py there the delay doubles up to _downDelay:
// failing requests every half a second make the game drop sounds placed on the battlefield
LiveConsole.prototype.poll = function (_base, _idleDelay, _downDelay, _lastDelay)
{
    var self = this;
    this.request("GET", _base + "/poll?client=" + this.mClient, null, function (_status, _text)
    {
        var delay = _status == 204 ? _idleDelay : Math.min(_downDelay, Math.max(_idleDelay, _lastDelay || 0) * 2);
        if (_status == 200)
        {
            delay = 0;
            try
            {
                self.run(_base, JSON.parse(_text));
            }
            catch (e)
            {
                console.error("LiveConsole: " + e);
                delay = _downDelay;
            }
        }
        setTimeout(function () { self.poll(_base, _idleDelay, _downDelay, delay); }, delay);
    });
};

LiveConsole.prototype.run = function (_base, _cmd)
{
    var self = this;
    var reply = function (_res)
    {
        _res.id = _cmd.id;
        self.request("POST", _base + "/result", JSON.stringify(_res), function () {});
    };
    if (_cmd.lang == "sq")
    {
        if (this.mSQHandle == null) return reply({ok: false, error: "Squirrel side is not connected yet"});
        SQ.call(this.mSQHandle, "run", _cmd.code, reply);
        return;
    }
    var v;
    try
    {
        v = (0, eval)(_cmd.code);
    }
    catch (e)
    {
        return reply({ok: false, error: String(e)});
    }
    if (v != null && typeof v.then == "function")
        v.then(function (_r) { reply(self.jsValue(_r)); }, function (_e) { reply({ok: false, error: String(_e)}); });
    else
        reply(this.jsValue(v));
};

LiveConsole.prototype.jsValue = function (_v)
{
    if (_v === undefined) return {ok: true, value: "undefined"};
    if (typeof _v == "string") return {ok: true, value: _v};
    try
    {
        var s = JSON.stringify(_v, null, 2);
        if (s !== undefined) return {ok: true, value: s};
    }
    catch (e) {}
    return {ok: true, value: String(_v)};
};

registerScreen("LiveConsole", new LiveConsole());
