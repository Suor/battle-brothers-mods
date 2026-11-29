"use strict";

// Polls live.py's one-shot server on localhost for a command, runs it, posts the result back.
var LiveConsole = function ()
{
    this.mSQHandle = null;
    this.mURL = "http://127.0.0.1:7779";
    this.mIdleDelay = 500;    // no server: live.py isn't running a command
    this.mTimeout = 10000;
    this.poll();
};

LiveConsole.prototype.onConnection = function (_handle)
{
    this.mSQHandle = _handle;
};

LiveConsole.prototype.onDisconnection = function ()
{
    this.mSQHandle = null;
};

LiveConsole.prototype.request = function (_method, _path, _body, _done)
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
    x.open(_method, this.mURL + _path);
    x.send(_body);
};

LiveConsole.prototype.poll = function ()
{
    var self = this;
    this.request("GET", "/poll", null, function (_status, _text)
    {
        var got = false;
        try
        {
            if (_status == 200)
            {
                got = true;
                self.run(JSON.parse(_text));
            }
        }
        catch (e)
        {
            console.error("LiveConsole: " + e);
        }
        setTimeout(function () { self.poll(); }, got ? 0 : self.mIdleDelay);
    });
};

LiveConsole.prototype.run = function (_cmd)
{
    var self = this;
    var reply = function (_res)
    {
        _res.id = _cmd.id;
        self.request("POST", "/result", JSON.stringify(_res), function () {});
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
