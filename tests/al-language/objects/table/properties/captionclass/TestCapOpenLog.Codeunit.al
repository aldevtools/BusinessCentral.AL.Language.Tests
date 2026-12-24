// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

using System.Reflection;

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
codeunit 91110 "REC CapOpen Log"
{
    SingleInstance = true;

    var
        Calls: Text;
        Mode: Text;
        Runs: Boolean;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure RecordRuns(NewRuns: Boolean)
    begin
        Runs := NewRuns;
    end;

    // the runs of the table's own expression: only the expression tests record them.
    procedure AddRun(Entry: Text)
    begin
        if Runs then
            Calls += Entry;
    end;

    procedure Add(Entry: Text)
    begin
        Calls += Entry;
    end;

    procedure Take(): Text
    var
        Snapshot: Text;
    begin
        Snapshot := Calls;
        Clear(Calls);
        exit(Snapshot);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Caption Class", 'OnResolveCaptionClass', '', true, true)]
    local procedure OnResolve(CaptionArea: Text; CaptionExpr: Text; Language: Integer; var Caption: Text; var Resolved: Boolean)
    var
        Sink: Record "REC CapOpen Sink";
        Suffix: Text;
        Next: Integer;
    begin
        if CaptionArea <> 'CCL' then
            exit;
        if Language <> 1033 then
            Suffix := '@' + Format(Language);
        Calls += '[' + CaptionExpr + Suffix + ']';
        case Mode of
            'ERR':
                Error('CCL boom %1', CaptionExpr);
            'INS':
                begin
                    if Sink.FindLast() then
                        Next := Sink.EntryNo;
                    Sink.Init();
                    Sink.EntryNo := Next + 1;
                    Sink.Expr := CopyStr(CaptionExpr, 1, MaxStrLen(Sink.Expr));
                    Sink.Insert();
                end;
            'MSG':
                Message('CCL msg %1', CaptionExpr);
        end;
        if Mode <> 'EMPTY' then
            Caption := 'c:' + CaptionExpr
        else
            Caption := '';
        Resolved := true;
    end;
}
