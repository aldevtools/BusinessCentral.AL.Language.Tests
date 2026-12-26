// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/variant/variant-data-type
// Scope: in-scope (Cloud-compatible)
// Fixtures used: ALT Universal (60000), ALT Status, Probe Observer (codeunit 69160)
// BC versions: 27.5+
//
// The cells of TYP VarText Tests: a Variant (28 contents) from one source into one Text or Code place.
// local object: the interface, the event publisher and its subscriber are places under test; the others are the shared bodies of the tests.
interface "TYP VarText Taker"
{
    procedure TakeText(P: Text): Text;
    procedure TakeCode(P: Code[50]): Text;
    procedure Echo(V: Variant): Variant;
}

codeunit 52720 "TYP VarText Help" implements "TYP VarText Taker"
{
    procedure TakeText(P: Text): Text
    begin
        exit(P);
    end;

    procedure TakeCode(P: Code[50]): Text
    begin
        exit(P);
    end;

    procedure Echo(V: Variant): Variant
    begin
        exit(V);
    end;

    [IntegrationEvent(false, false)]
    procedure OnText(P: Text; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnCode(P: Code[50]; var Seen: Text)
    begin
    end;

    [IntegrationEvent(false, false)]
    procedure OnUnheard(P: Text)
    begin
    end;
}

codeunit 52721 "TYP VarText Subscriber"
{
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TYP VarText Help", OnText, '', false, false)]
    local procedure HearText(P: Text; var Seen: Text)
    begin
        Seen := P;
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"TYP VarText Help", OnCode, '', false, false)]
    local procedure HearCode(P: Code[50]; var Seen: Text)
    begin
        Seen := P;
    end;
}

codeunit 52722 "TYP VarText Cells"
{
    var
        Held: Variant;
        Several: array[2] of Variant;
        Yes: Boolean;

    procedure ContentNames(): List of [Text]
    var
        AllNames: Text;
    begin
        AllNames := 'integer,biginteger,decimal,true,false,date,blank date,closing date,time,blank time,datetime,blank datetime,duration,zero duration,option,option field,enum,transaction type,record id,record,text,code,label,char,byte,guid,date formula,unassigned';
        exit(AllNames.Split(','));
    end;

    // The contents that are no text.
    procedure RaisingNames(): List of [Text]
    begin
        exit(ContentNames().GetRange(1, 20));
    end;

    // Every cell name of Run.
    procedure CellNames() Names: List of [Text]
    var
        Places: Text;
        MorePlaces: Text;
        Place: Text;
        Source: Text;
    begin
        Places := 'text variable,code variable,text field,code field,exit text,exit code,text array element,code array element,argument text,argument code,try argument text,try argument code,interface argument text,interface argument code,event argument text,event argument code,list add,dictionary key';
        MorePlaces := 'event argument without subscriber,list set,list insert,list contains,list index of,list remove,dictionary value,dictionary set,dictionary contains key,text builder append,strlen,uppercase,copystr,strpos';
        foreach Source in 'variable,function result,codeunit function result,interface function result,array element,conditional'.Split(',') do
            foreach Place in Places.Split(',') do
                Names.Add(Place + ' from ' + Source);
        foreach Place in MorePlaces.Split(',') do
            Names.Add(Place + ' from variable');
    end;

    procedure Fill(Content: Text) V: Variant
    var
        Universal: Record "ALT Universal";
        ADuration: Duration;
        ZeroDuration: Duration;
        AnOption: Option Alpha,Beta;
        ACode: Code[10];
        AChar: Char;
        AByte: Byte;
        AGuid: Guid;
        ADateFormula: DateFormula;
        ALabel: Label 'a label', Locked = true;
        OpenRef: RecordRef;
        ClosedRef: RecordRef;
    begin
        Universal."Entry No." := 7;
        Universal."Option Field" := 1;
        ADuration := 65;
        AnOption := AnOption::Beta;
        ACode := 'C1';
        AChar := 'A';
        AByte := 65;
        Evaluate(AGuid, '{5C4E1F0A-9B3D-4E2F-8A1B-0C2D3E4F5A6B}');
        Evaluate(ADateFormula, '<1D>');
        case Content of
            'integer':
                V := 3;
            'biginteger':
                V := 3000000000L;
            'decimal':
                V := 1.5;
            'true':
                V := true;
            'false':
                V := false;
            'date':
                V := 20260131D;
            'blank date':
                V := 0D;
            'closing date':
                V := ClosingDate(20260131D);
            'time':
                V := 120000T;
            'blank time':
                V := 0T;
            'datetime':
                V := CreateDateTime(20260131D, 120000T);
            'blank datetime':
                V := 0DT;
            'duration':
                V := ADuration;
            'zero duration':
                V := ZeroDuration;
            'option':
                V := AnOption;
            'option field':
                V := Universal."Option Field";
            'enum':
                V := Universal."Status Field";
            'transaction type':
                V := TransactionType::Update;
            'record id':
                V := Universal.RecordId();
            'record':
                V := Universal;
            'record ref':
                begin
                    OpenRef.GetTable(Universal);
                    V := OpenRef;
                end;
            'closed record ref':
                V := ClosedRef;
            'text':
                V := 'abc';
            'code':
                V := ACode;
            'label':
                V := ALabel;
            'char':
                V := AChar;
            'byte':
                V := AByte;
            'guid':
                V := AGuid;
            'date formula':
                V := ADateFormula;
        end;
    end;

    // Runs one cell. A TryFunction, so that the caller reads the error of any content.
    [TryFunction]
    procedure Run(Cell: Text; Content: Text; var Result: Text)
    var
        Universal: Record "ALT Universal";
        Help: Codeunit "TYP VarText Help";
        Taker: Interface "TYP VarText Taker";
        Items: List of [Text];
        Pairs: Dictionary of [Text, Text];
        Builder: TextBuilder;
        AsText: Text;
        AsCode: Code[50];
        Texts: array[2] of Text;
        Codes: array[2] of Code[50];
    begin
        Result := '';
        Held := Fill(Content);
        Several[2] := Held;
        Taker := Help;
        Yes := true;
        case Cell of
            'text variable from variable':
                begin
                    AsText := Held;
                    Result := AsText;
                end;
            'code variable from variable':
                begin
                    AsCode := Held;
                    Result := AsCode;
                end;
            'text field from variable':
                begin
                    Universal."Text Field" := Held;
                    Result := Universal."Text Field";
                end;
            'code field from variable':
                begin
                    Universal."Code Field" := Held;
                    Result := Universal."Code Field";
                end;
            'exit text from variable':
                Result := ExitTextVariable();
            'exit code from variable':
                Result := ExitCodeVariable();
            'text array element from variable':
                begin
                    Texts[2] := Held;
                    Result := Texts[2];
                end;
            'code array element from variable':
                begin
                    Codes[2] := Held;
                    Result := Codes[2];
                end;
            'argument text from variable':
                Result := Help.TakeText(Held);
            'argument code from variable':
                Result := Help.TakeCode(Held);
            'try argument text from variable':
                begin
                    if TryTakeText(Held, Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'try argument code from variable':
                begin
                    if TryTakeCode(Held, Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'interface argument text from variable':
                Result := Taker.TakeText(Held);
            'interface argument code from variable':
                Result := Taker.TakeCode(Held);
            'event argument text from variable':
                Help.OnText(Held, Result);
            'event argument code from variable':
                Help.OnCode(Held, Result);
            'list add from variable':
                begin
                    Items.Add(Held);
                    Result := Items.Get(1);
                end;
            'dictionary key from variable':
                begin
                    Pairs.Add(Held, 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'text variable from function result':
                begin
                    AsText := Echo();
                    Result := AsText;
                end;
            'code variable from function result':
                begin
                    AsCode := Echo();
                    Result := AsCode;
                end;
            'text field from function result':
                begin
                    Universal."Text Field" := Echo();
                    Result := Universal."Text Field";
                end;
            'code field from function result':
                begin
                    Universal."Code Field" := Echo();
                    Result := Universal."Code Field";
                end;
            'exit text from function result':
                Result := ExitTextFunctionResult();
            'exit code from function result':
                Result := ExitCodeFunctionResult();
            'text array element from function result':
                begin
                    Texts[2] := Echo();
                    Result := Texts[2];
                end;
            'code array element from function result':
                begin
                    Codes[2] := Echo();
                    Result := Codes[2];
                end;
            'argument text from function result':
                Result := Help.TakeText(Echo());
            'argument code from function result':
                Result := Help.TakeCode(Echo());
            'try argument text from function result':
                begin
                    if TryTakeText(Echo(), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'try argument code from function result':
                begin
                    if TryTakeCode(Echo(), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'interface argument text from function result':
                Result := Taker.TakeText(Echo());
            'interface argument code from function result':
                Result := Taker.TakeCode(Echo());
            'event argument text from function result':
                Help.OnText(Echo(), Result);
            'event argument code from function result':
                Help.OnCode(Echo(), Result);
            'list add from function result':
                begin
                    Items.Add(Echo());
                    Result := Items.Get(1);
                end;
            'dictionary key from function result':
                begin
                    Pairs.Add(Echo(), 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'text variable from codeunit function result':
                begin
                    AsText := Help.Echo(Held);
                    Result := AsText;
                end;
            'code variable from codeunit function result':
                begin
                    AsCode := Help.Echo(Held);
                    Result := AsCode;
                end;
            'text field from codeunit function result':
                begin
                    Universal."Text Field" := Help.Echo(Held);
                    Result := Universal."Text Field";
                end;
            'code field from codeunit function result':
                begin
                    Universal."Code Field" := Help.Echo(Held);
                    Result := Universal."Code Field";
                end;
            'exit text from codeunit function result':
                Result := ExitTextCodeunitFunctionResult();
            'exit code from codeunit function result':
                Result := ExitCodeCodeunitFunctionResult();
            'text array element from codeunit function result':
                begin
                    Texts[2] := Help.Echo(Held);
                    Result := Texts[2];
                end;
            'code array element from codeunit function result':
                begin
                    Codes[2] := Help.Echo(Held);
                    Result := Codes[2];
                end;
            'argument text from codeunit function result':
                Result := Help.TakeText(Help.Echo(Held));
            'argument code from codeunit function result':
                Result := Help.TakeCode(Help.Echo(Held));
            'try argument text from codeunit function result':
                begin
                    if TryTakeText(Help.Echo(Held), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'try argument code from codeunit function result':
                begin
                    if TryTakeCode(Help.Echo(Held), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'interface argument text from codeunit function result':
                Result := Taker.TakeText(Help.Echo(Held));
            'interface argument code from codeunit function result':
                Result := Taker.TakeCode(Help.Echo(Held));
            'event argument text from codeunit function result':
                Help.OnText(Help.Echo(Held), Result);
            'event argument code from codeunit function result':
                Help.OnCode(Help.Echo(Held), Result);
            'list add from codeunit function result':
                begin
                    Items.Add(Help.Echo(Held));
                    Result := Items.Get(1);
                end;
            'dictionary key from codeunit function result':
                begin
                    Pairs.Add(Help.Echo(Held), 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'text variable from interface function result':
                begin
                    AsText := Taker.Echo(Held);
                    Result := AsText;
                end;
            'code variable from interface function result':
                begin
                    AsCode := Taker.Echo(Held);
                    Result := AsCode;
                end;
            'text field from interface function result':
                begin
                    Universal."Text Field" := Taker.Echo(Held);
                    Result := Universal."Text Field";
                end;
            'code field from interface function result':
                begin
                    Universal."Code Field" := Taker.Echo(Held);
                    Result := Universal."Code Field";
                end;
            'exit text from interface function result':
                Result := ExitTextInterfaceFunctionResult();
            'exit code from interface function result':
                Result := ExitCodeInterfaceFunctionResult();
            'text array element from interface function result':
                begin
                    Texts[2] := Taker.Echo(Held);
                    Result := Texts[2];
                end;
            'code array element from interface function result':
                begin
                    Codes[2] := Taker.Echo(Held);
                    Result := Codes[2];
                end;
            'argument text from interface function result':
                Result := Help.TakeText(Taker.Echo(Held));
            'argument code from interface function result':
                Result := Help.TakeCode(Taker.Echo(Held));
            'try argument text from interface function result':
                begin
                    if TryTakeText(Taker.Echo(Held), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'try argument code from interface function result':
                begin
                    if TryTakeCode(Taker.Echo(Held), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'interface argument text from interface function result':
                Result := Taker.TakeText(Taker.Echo(Held));
            'interface argument code from interface function result':
                Result := Taker.TakeCode(Taker.Echo(Held));
            'event argument text from interface function result':
                Help.OnText(Taker.Echo(Held), Result);
            'event argument code from interface function result':
                Help.OnCode(Taker.Echo(Held), Result);
            'list add from interface function result':
                begin
                    Items.Add(Taker.Echo(Held));
                    Result := Items.Get(1);
                end;
            'dictionary key from interface function result':
                begin
                    Pairs.Add(Taker.Echo(Held), 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'text variable from array element':
                begin
                    AsText := Several[2];
                    Result := AsText;
                end;
            'code variable from array element':
                begin
                    AsCode := Several[2];
                    Result := AsCode;
                end;
            'text field from array element':
                begin
                    Universal."Text Field" := Several[2];
                    Result := Universal."Text Field";
                end;
            'code field from array element':
                begin
                    Universal."Code Field" := Several[2];
                    Result := Universal."Code Field";
                end;
            'exit text from array element':
                Result := ExitTextArrayElement();
            'exit code from array element':
                Result := ExitCodeArrayElement();
            'text array element from array element':
                begin
                    Texts[2] := Several[2];
                    Result := Texts[2];
                end;
            'code array element from array element':
                begin
                    Codes[2] := Several[2];
                    Result := Codes[2];
                end;
            'argument text from array element':
                Result := Help.TakeText(Several[2]);
            'argument code from array element':
                Result := Help.TakeCode(Several[2]);
            'try argument text from array element':
                begin
                    if TryTakeText(Several[2], Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'try argument code from array element':
                begin
                    if TryTakeCode(Several[2], Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'interface argument text from array element':
                Result := Taker.TakeText(Several[2]);
            'interface argument code from array element':
                Result := Taker.TakeCode(Several[2]);
            'event argument text from array element':
                Help.OnText(Several[2], Result);
            'event argument code from array element':
                Help.OnCode(Several[2], Result);
            'list add from array element':
                begin
                    Items.Add(Several[2]);
                    Result := Items.Get(1);
                end;
            'dictionary key from array element':
                begin
                    Pairs.Add(Several[2], 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'text variable from conditional':
                begin
                    AsText := (Yes ? Held : Several[1]);
                    Result := AsText;
                end;
            'code variable from conditional':
                begin
                    AsCode := (Yes ? Held : Several[1]);
                    Result := AsCode;
                end;
            'text field from conditional':
                begin
                    Universal."Text Field" := (Yes ? Held : Several[1]);
                    Result := Universal."Text Field";
                end;
            'code field from conditional':
                begin
                    Universal."Code Field" := (Yes ? Held : Several[1]);
                    Result := Universal."Code Field";
                end;
            'exit text from conditional':
                Result := ExitTextConditional();
            'exit code from conditional':
                Result := ExitCodeConditional();
            'text array element from conditional':
                begin
                    Texts[2] := (Yes ? Held : Several[1]);
                    Result := Texts[2];
                end;
            'code array element from conditional':
                begin
                    Codes[2] := (Yes ? Held : Several[1]);
                    Result := Codes[2];
                end;
            'argument text from conditional':
                Result := Help.TakeText((Yes ? Held : Several[1]));
            'argument code from conditional':
                Result := Help.TakeCode((Yes ? Held : Several[1]));
            'try argument text from conditional':
                begin
                    if TryTakeText((Yes ? Held : Several[1]), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'try argument code from conditional':
                begin
                    if TryTakeCode((Yes ? Held : Several[1]), Result) then
                        Result += ' (try succeeded)'
                    else
                        Result := 'try failed: ' + GetLastErrorCode();
                end;
            'interface argument text from conditional':
                Result := Taker.TakeText((Yes ? Held : Several[1]));
            'interface argument code from conditional':
                Result := Taker.TakeCode((Yes ? Held : Several[1]));
            'event argument text from conditional':
                Help.OnText((Yes ? Held : Several[1]), Result);
            'event argument code from conditional':
                Help.OnCode((Yes ? Held : Several[1]), Result);
            'list add from conditional':
                begin
                    Items.Add((Yes ? Held : Several[1]));
                    Result := Items.Get(1);
                end;
            'dictionary key from conditional':
                begin
                    Pairs.Add((Yes ? Held : Several[1]), 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'event argument without subscriber from variable':
                begin
                    Help.OnUnheard(Held);
                    Result := 'returned';
                end;
            'list set from variable':
                begin
                    Items.Add('x');
                    Items.Set(1, Held);
                    Result := Items.Get(1);
                end;
            'list insert from variable':
                begin
                    Items.Add('x');
                    Items.Insert(1, Held);
                    Result := Items.Get(1);
                end;
            'list contains from variable':
                begin
                    Items.Add('abc');
                    Result := Format(Items.Contains(Held));
                end;
            'list index of from variable':
                begin
                    Items.Add('abc');
                    Result := Format(Items.IndexOf(Held));
                end;
            'list remove from variable':
                begin
                    Items.Add('abc');
                    Result := Format(Items.Remove(Held));
                end;
            'dictionary value from variable':
                begin
                    Pairs.Add('x', Held);
                    Result := Pairs.Get('x');
                end;
            'dictionary set from variable':
                begin
                    Pairs.Set(Held, 'x');
                    Result := Pairs.Keys().Get(1);
                end;
            'dictionary contains key from variable':
                begin
                    Pairs.Add('abc', 'x');
                    Result := Format(Pairs.ContainsKey(Held));
                end;
            'text builder append from variable':
                begin
                    Builder.Append(Held);
                    Result := Builder.ToText();
                end;
            'strlen from variable':
                Result := Format(StrLen(Held));
            'uppercase from variable':
                Result := UpperCase(Held);
            'copystr from variable':
                Result := CopyStr(Held, 1, 2);
            'strpos from variable':
                Result := Format(StrPos(Held, 'b'));
            else
                Error('no such cell: %1', Cell);
        end;
    end;

    local procedure Echo(): Variant
    begin
        exit(Held);
    end;

    [TryFunction]
    local procedure TryTakeText(P: Text; var Taken: Text)
    begin
        Taken := P;
    end;

    [TryFunction]
    local procedure TryTakeCode(P: Code[50]; var Taken: Text)
    begin
        Taken := P;
    end;

    local procedure ExitTextVariable(): Text
    begin
        exit(Held);
    end;

    local procedure ExitCodeVariable(): Code[50]
    begin
        exit(Held);
    end;

    local procedure ExitTextFunctionResult(): Text
    begin
        exit(Echo());
    end;

    local procedure ExitCodeFunctionResult(): Code[50]
    begin
        exit(Echo());
    end;

    local procedure ExitTextCodeunitFunctionResult(): Text
    var
        Help: Codeunit "TYP VarText Help";
        Taker: Interface "TYP VarText Taker";
    begin
        exit(Help.Echo(Held));
    end;

    local procedure ExitCodeCodeunitFunctionResult(): Code[50]
    var
        Help: Codeunit "TYP VarText Help";
        Taker: Interface "TYP VarText Taker";
    begin
        exit(Help.Echo(Held));
    end;

    local procedure ExitTextInterfaceFunctionResult(): Text
    var
        Help: Codeunit "TYP VarText Help";
        Taker: Interface "TYP VarText Taker";
    begin
        Taker := Help;
        exit(Taker.Echo(Held));
    end;

    local procedure ExitCodeInterfaceFunctionResult(): Code[50]
    var
        Help: Codeunit "TYP VarText Help";
        Taker: Interface "TYP VarText Taker";
    begin
        Taker := Help;
        exit(Taker.Echo(Held));
    end;

    local procedure ExitTextArrayElement(): Text
    begin
        exit(Several[2]);
    end;

    local procedure ExitCodeArrayElement(): Code[50]
    begin
        exit(Several[2]);
    end;

    local procedure ExitTextConditional(): Text
    begin
        exit((Yes ? Held : Several[1]));
    end;

    local procedure ExitCodeConditional(): Code[50]
    begin
        exit((Yes ? Held : Several[1]));
    end;
}
