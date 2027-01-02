// Objects of the xRec-as-a-parameter probe (al-runner issue 6924); tests in
//   tests/al-language/table-objects/extensions/xrec-rec-methods/XRecParam*Tests.al.
// BC versions: 27, 28, 29

codeunit 79210 "XRP S Subs"
{
    var
        Log: Codeunit "XRP S Log";

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRP S Cu", 'OnPVar', '', false, false)]
    local procedure OnPVar(var R: Record "XRP S Tbl"; var X: Record "XRP S Tbl")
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

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"XRP S Cu", 'OnPVal', '', false, false)]
    local procedure OnPVal(var R: Record "XRP S Tbl"; X: Record "XRP S Tbl")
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
