// Objects of the xRec-as-a-parameter probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecParam*Tests.al.
// BC versions: 27, 28, 29

codeunit 79205 "XRP O Cu"
{
    var
        Log: Codeunit "XRP O Log";

    procedure RunVar(var R: Record "XRP O Tbl"; var X: Record "XRP O Tbl")
    begin
        Log.Put('c<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        R.V := 'rch';
        R.Kind := R.Kind::RCh;
        Log.Put('c=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        X.V := 'xch';
        X.Kind := X.Kind::XCh;
        Log.Put('c>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
    end;

    procedure RaiseVar(var R: Record "XRP O Tbl"; var X: Record "XRP O Tbl")
    begin
        Log.Put('r<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        OnPVar(R, X);
        Log.Put('r=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        R.EPlain();
        Log.Put('r>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPVar(var R: Record "XRP O Tbl"; var X: Record "XRP O Tbl")
    begin
    end;

    procedure RunVal(var R: Record "XRP O Tbl"; X: Record "XRP O Tbl")
    begin
        Log.Put('c<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        R.V := 'rch';
        R.Kind := R.Kind::RCh;
        Log.Put('c=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        X.V := 'xch';
        X.Kind := X.Kind::XCh;
        Log.Put('c>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
    end;

    procedure RaiseVal(var R: Record "XRP O Tbl"; X: Record "XRP O Tbl")
    begin
        Log.Put('r<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        OnPVal(R, X);
        Log.Put('r=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        R.EPlain();
        Log.Put('r>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
    end;

    [IntegrationEvent(false, false)]
    local procedure OnPVal(var R: Record "XRP O Tbl"; X: Record "XRP O Tbl")
    begin
    end;
}
