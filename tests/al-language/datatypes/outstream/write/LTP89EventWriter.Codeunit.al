// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/eventsubscriber
// Scope: in-scope
// Fixtures used: none
// Probe (aldevtools/BusinessCentral.AL.Runner#11695): writes to the stream a report event hands to its subscriber. Only the test codeunit
//   "LT P89 Stream Events" binds it.
// local object: the stream under test exists only inside a subscriber of its own.

codeunit 74322 "LT P89 Event Writer"
{
    EventSubscriberInstance = Manual;

    var
        Which: Text;
        Returned: Text;

    procedure Choose(NewWhich: Text)
    begin
        Which := NewWhich;
        Returned := 'not raised';
    end;

    procedure Result(): Text
    begin
        exit(Returned);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::ReportManagement, OnCustomDocumentMergerEx, '', true, true)]
    local procedure OnMerge(ObjectID: Integer; ReportAction: Option SaveAsPdf,SaveAsWord,SaveAsExcel,Preview,Print,SaveAsHtml; ObjectPayload: JsonObject; var XmlData: InStream; LayoutData: InStream; var DocumentStream: OutStream; var IsHandled: Boolean)
    begin
        WriteOne(DocumentStream);
        IsHandled := true;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Reporting Triggers", 'OnDocumentReady', '', false, false)]
    local procedure OnReady(ObjectId: Integer; ObjectPayload: JsonObject; DocumentStream: InStream; var TargetStream: OutStream; var Success: Boolean)
    begin
        WriteOne(TargetStream);
        Success := true;
    end;

    // 'length <n>', 'latin <n>' and 'pair <n>' are Write(Text, n); the others name their statement.
    local procedure WriteOne(var Out: OutStream)
    var
        Big: BigText;
        Ch: Char;
        Kind: Text;
        V: Text;
        N: Integer;
        Len: Integer;
    begin
        Kind := Which.Split(' ').Get(1);
        if Which.Contains(' ') then
            Evaluate(Len, Which.Split(' ').Get(2));
        case Kind of
            'length':
                N := Out.Write('abcde', Len);
            'latin':
                N := Out.Write('aéüb', Len);
            'pair':
                begin
                    V := 'a--b';
                    V[2] := 55357;
                    V[3] := 56832;
                    N := Out.Write(V, Len);
                end;
            'write':
                N := Out.Write('aéЖ€');
            'writetext':
                N := Out.WriteText('aéЖ€');
            'char':
                begin
                    Ch := 233;
                    N := Out.Write(Ch, 1);
                end;
            'bigtext':
                begin
                    Big.AddText('aéЖ€');
                    Big.Write(Out);
                end;
        end;
        Returned := Format(N);
    end;
}
