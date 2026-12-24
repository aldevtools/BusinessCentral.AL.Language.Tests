// Objects of the xRec-as-a-parameter probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecParam*Tests.al.
// BC versions: 27, 28, 29

codeunit 79212 "XRP O Subs"
{
    var
        Log: Codeunit "XRP O Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRP O Cu", 'OnPVar', '', false, false)]
    local procedure OnPVar(var R: Record "XRP O Tbl"; var X: Record "XRP O Tbl")
    begin
        Log.Put('s<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        if not Log.SubChanges() then
            exit;
        R.V := 'sub';
        R.Kind := R.Kind::SCh;
        Log.Put('s=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        X.V := 'sxc';
        X.Kind := X.Kind::SXc;
        Log.Put('s>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRP O Cu", 'OnPVal', '', false, false)]
    local procedure OnPVal(var R: Record "XRP O Tbl"; X: Record "XRP O Tbl")
    begin
        Log.Put('s<', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        if not Log.SubChanges() then
            exit;
        R.V := 'sub';
        R.Kind := R.Kind::SCh;
        Log.Put('s=', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
        X.V := 'sxc';
        X.Kind := X.Kind::SXc;
        Log.Put('s>', Log.Fmt(X.K, X.V, X.Kind), Log.Fmt(R.K, R.V, R.Kind));
    end;
}
