// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), Temp Blob (Base Application); own tables 72973-72976, log 72977, xmlports 72978-72981, test codeunit 72982
// Probe: observe probe; every literal asserted below is what the corpus CI service tiers produced. Follow-up of XpAutoUpdateAssign.al (child rows given as attributes).
// Facts: an XmlPort import where a child row is skipped (currXMLport.Skip in the OnAfterInitRecord of its table element) and the child's
//   fields are ELEMENTS of the input (<Language><Tag>en</Tag></Language>), as a fieldelement or a textelement with a trigger. Which triggers run, in
//   what order, whether the row is stored, and what the parent sees; for a suite that is skipped or stored, a Language row whose key is
//   stored, UseTemporary, AutoReplace and AutoUpdate on the child, and Break, BreakUnbound and Quit called from the trigger of a
//   fieldelement or of a textelement of the child.
//   Measured: the element form behaves like the attribute form of XpAutoUpdateAssign.al. A child row whose OnAfterInitRecord calls Skip
//   (below a skipped suite, or below a stored one) runs no other trigger: not the OnAfterAssignField of its fieldelement, not the
//   OnAfterAssignVariable of its textelement, not its OnBeforeInsertRecord or OnAfterInsertRecord, and no trigger of its own child rows
//   (an Evaluator below a skipped Line does not even run OnAfterInitRecord); the row is not stored, and the parent suite is stored as
//   if the child was not in the document. The same holds for a Language row whose key is stored, with UseTemporary (the temporary
//   table gets no row), AutoReplace and AutoUpdate (new and stored key). A Break, BreakUnbound or Quit in the trigger of a fieldelement
//   or textelement of such a row never runs, so the next suite is imported. Below a suite that is not skipped, Break and BreakUnbound in
//   that trigger change nothing visible, and Quit ends the import after the suite row is stored, without an error.
// BC versions: 29 (27 and 28 by CI)

table 72973 "LT XSE Suite"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Description; Text[50]) { }
        field(3; AppId; Text[30]) { }
        field(4; Hash; Text[30]) { }
        field(5; Validation; Boolean) { }
        field(6; Runner; Integer) { }
    }

    keys { key(PK; Code) { Clustered = true; } }

    trigger OnInsert()
    begin
        if Runner = 0 then
            Runner := 7;
    end;
}

table 72974 "LT XSE Lang"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; SuiteCode; Code[20]) { }
        field(2; Tag; Text[10]) { }
        field(3; Validation; Boolean) { }
    }

    keys { key(PK; SuiteCode, Tag) { Clustered = true; } }
}

table 72975 "LT XSE Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; SuiteCode; Code[20]) { }
        field(2; LineNo; Integer) { }
        field(3; Cu; Integer) { }
    }

    keys { key(PK; SuiteCode, LineNo) { Clustered = true; } }
}

table 72976 "LT XSE Eval"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; SuiteCode; Code[20]) { }
        field(2; LineNo; Integer) { }
        field(3; Name; Text[30]) { }
    }

    keys { key(PK; SuiteCode, LineNo, Name) { Clustered = true; } }
}

codeunit 72977 "LT XSE Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure SuiteRow(S: Record "LT XSE Suite"): Text
    begin
        exit(S.Code + '/' + S.Description + '/' + S.AppId + '/' + S.Hash + '/' + Format(S.Validation) + '/' + Format(S.Runner));
    end;

    procedure Take(): Text
    var
        Result: Text;
    begin
        Result := Entries;
        Entries := '';
        exit(Result);
    end;
}

// Element form: the Language, Evaluator and Line rows carry their fields as fieldelement and textelement children. SkipChildren makes every child row call Skip.
xmlport 72978 "LT XSE ElemLog"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XSE Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XSE Suite";
                    begin
                        L.Add('code:' + L.SuiteRow(Suite));
                        Other.SetRange(Code, Suite.Code);
                        if Other.FindFirst() then
                            if Other.AppId = CallerApp then
                                if Other.Hash = CallerHash then begin
                                    Skipped.Add(Suite.Code);
                                    currXMLport.Skip();
                                end else
                                    Other.Delete()
                            else
                                Error('Suite %1 belongs to another app.', Suite.Code);
                        Suite.AppId := CallerApp;
                        Suite.Hash := CallerHash;
                    end;
                }
                fieldattribute(Description; Suite.Description) { Occurrence = Optional; }
                textattribute(SuiteValidation)
                {
                    XmlName = 'Validation';
                    Occurrence = Optional;

                    trigger OnAfterAssignVariable()
                    begin
                        Suite.Validation := UpperCase(SuiteValidation) = 'TRUE';
                    end;
                }
                tableelement(SuiteLang; "LT XSE Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';

                    fieldelement(Tag; SuiteLang.Tag)
                    {
                        trigger OnAfterAssignField()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                            case SuiteLang.Tag of
                                'brk':
                                    currXMLport.Break();
                                'bu':
                                    currXMLport.BreakUnbound();
                                'quit':
                                    currXMLport.Quit();
                            end;
                        end;
                    }
                    textelement(LangValidation)
                    {
                        XmlName = 'Validation';
                        MinOccurs = Zero;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lv:' + SuiteLang.SuiteCode + '/' + LangValidation);
                            SuiteLang.Validation := UpperCase(LangValidation) = 'TRUE';
                            case LangValidation of
                                'brk':
                                    currXMLport.Break();
                                'bu':
                                    currXMLport.BreakUnbound();
                                'quit':
                                    currXMLport.Quit();
                            end;
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('li:' + Suite.Code);
                        if SkipChildren or Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        L.Add('lb:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        L.Add('la:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;
                }
                tableelement(SuiteEval; "LT XSE Eval")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Evaluator';
                    SourceTableView = where(LineNo = const(0));

                    fieldelement(Name; SuiteEval.Name)
                    {
                        trigger OnAfterAssignField()
                        begin
                            L.Add('sn:' + SuiteEval.SuiteCode + '/' + SuiteEval.Name);
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('si:' + Suite.Code);
                        if SkipChildren or Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        L.Add('sb:' + SuiteEval.SuiteCode + '/' + SuiteEval.Name);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        L.Add('sa:' + SuiteEval.SuiteCode + '/' + SuiteEval.Name);
                    end;
                }
                tableelement(Line; "LT XSE Line")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Line';

                    fieldelement(Cu; Line.Cu)
                    {
                        trigger OnAfterAssignField()
                        begin
                            L.Add('nc:' + Line.SuiteCode + '/' + Format(Line.Cu));
                        end;
                    }
                    textelement(LineNote)
                    {
                        XmlName = 'Note';
                        MinOccurs = Zero;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('nt:' + Line.SuiteCode + '/' + LineNote);
                        end;
                    }
                    tableelement(LineEval; "LT XSE Eval")
                    {
                        LinkTable = Line;
                        LinkFields = SuiteCode = field(SuiteCode), LineNo = field(LineNo);
                        MinOccurs = Zero;
                        XmlName = 'Evaluator';

                        fieldelement(Name; LineEval.Name)
                        {
                            trigger OnAfterAssignField()
                            begin
                                L.Add('en:' + LineEval.SuiteCode + '/' + Format(LineEval.LineNo) + '/' + LineEval.Name);
                            end;
                        }

                        trigger OnAfterInitRecord()
                        begin
                            L.Add('ei:' + Suite.Code);
                            if SkipChildren or Skipped.Contains(Suite.Code) then
                                currXMLport.Skip();
                        end;

                        trigger OnBeforeInsertRecord()
                        begin
                            L.Add('eb:' + LineEval.SuiteCode + '/' + Format(Line.LineNo) + '/' + LineEval.Name);
                            LineEval.LineNo := Line.LineNo;
                        end;

                        trigger OnAfterInsertRecord()
                        begin
                            L.Add('ea:' + LineEval.SuiteCode + '/' + Format(LineEval.LineNo) + '/' + LineEval.Name);
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('ni:' + Suite.Code);
                        if SkipChildren or Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    var
                        Last: Record "LT XSE Line";
                    begin
                        Last.SetRange(SuiteCode, Suite.Code);
                        if Last.FindLast() then;
                        Line.LineNo := Last.LineNo + 10000;
                        L.Add('nb:' + Line.SuiteCode + '/' + Format(Line.LineNo) + '/' + Format(Line.Cu));
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        L.Add('na:' + Line.SuiteCode + '/' + Format(Line.LineNo) + '/' + Format(Line.Cu));
                    end;
                }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.SuiteRow(Suite));
                    if Skipped.Contains(Suite.Code) then
                        currXMLport.Skip();
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.SuiteRow(Suite));
                end;

                trigger OnAfterModifyRecord()
                begin
                    L.Add('am:' + L.SuiteRow(Suite));
                end;
            }
        }
    }

    procedure SetCaller(App: Text[30]; HashValue: Text[30])
    begin
        CallerApp := App;
        CallerHash := HashValue;
    end;

    procedure SetSkipChildren(Value: Boolean)
    begin
        SkipChildren := Value;
    end;

    var
        L: Codeunit "LT XSE Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
        SkipChildren: Boolean;
}

// local object: its schema (the skipped-suite shape reduced to a Language element in element form, which has UseTemporary = true) is under test.
xmlport 72979 "LT XSE ElemTemp"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XSE Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XSE Suite";
                    begin
                        L.Add('code:' + L.SuiteRow(Suite));
                        Other.SetRange(Code, Suite.Code);
                        if Other.FindFirst() then
                            if Other.AppId = CallerApp then
                                if Other.Hash = CallerHash then begin
                                    Skipped.Add(Suite.Code);
                                    currXMLport.Skip();
                                end else
                                    Other.Delete()
                            else
                                Error('Suite %1 belongs to another app.', Suite.Code);
                        Suite.AppId := CallerApp;
                        Suite.Hash := CallerHash;
                    end;
                }
                fieldattribute(Description; Suite.Description) { Occurrence = Optional; }
                tableelement(SuiteLang; "LT XSE Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';
                    UseTemporary = true;
                    fieldelement(Tag; SuiteLang.Tag)
                    {
                        trigger OnAfterAssignField()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                        end;
                    }
                    textelement(LangValidation)
                    {
                        XmlName = 'Validation';
                        MinOccurs = Zero;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lv:' + SuiteLang.SuiteCode + '/' + LangValidation);
                            SuiteLang.Validation := UpperCase(LangValidation) = 'TRUE';
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('li:' + Suite.Code);
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        L.Add('lb:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        L.Add('la:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        L.Add('lm:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag + '/' + Format(SuiteLang.Validation));
                    end;
                }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.SuiteRow(Suite));
                    if Skipped.Contains(Suite.Code) then
                        currXMLport.Skip();
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.SuiteRow(Suite));
                end;

                trigger OnAfterModifyRecord()
                begin
                    L.Add('am:' + L.SuiteRow(Suite));
                end;
            }
        }
    }

    procedure SetCaller(App: Text[30]; HashValue: Text[30])
    begin
        CallerApp := App;
        CallerHash := HashValue;
    end;

    procedure TempRows(): Text
    var
        Txt: Text;
    begin
        if SuiteLang.FindSet() then
            repeat
                Txt += 'T' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag + '/' + Format(SuiteLang.Validation) + ';';
            until SuiteLang.Next() = 0;
        exit(Txt);
    end;

    var
        L: Codeunit "LT XSE Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (the skipped-suite shape reduced to a Language element in element form, which has AutoReplace = true) is under test.
xmlport 72980 "LT XSE ElemRepl"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XSE Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XSE Suite";
                    begin
                        L.Add('code:' + L.SuiteRow(Suite));
                        Other.SetRange(Code, Suite.Code);
                        if Other.FindFirst() then
                            if Other.AppId = CallerApp then
                                if Other.Hash = CallerHash then begin
                                    Skipped.Add(Suite.Code);
                                    currXMLport.Skip();
                                end else
                                    Other.Delete()
                            else
                                Error('Suite %1 belongs to another app.', Suite.Code);
                        Suite.AppId := CallerApp;
                        Suite.Hash := CallerHash;
                    end;
                }
                fieldattribute(Description; Suite.Description) { Occurrence = Optional; }
                tableelement(SuiteLang; "LT XSE Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';
                    AutoReplace = true;
                    fieldelement(Tag; SuiteLang.Tag)
                    {
                        trigger OnAfterAssignField()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                        end;
                    }
                    textelement(LangValidation)
                    {
                        XmlName = 'Validation';
                        MinOccurs = Zero;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lv:' + SuiteLang.SuiteCode + '/' + LangValidation);
                            SuiteLang.Validation := UpperCase(LangValidation) = 'TRUE';
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('li:' + Suite.Code);
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        L.Add('lb:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        L.Add('la:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        L.Add('lm:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag + '/' + Format(SuiteLang.Validation));
                    end;
                }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.SuiteRow(Suite));
                    if Skipped.Contains(Suite.Code) then
                        currXMLport.Skip();
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.SuiteRow(Suite));
                end;

                trigger OnAfterModifyRecord()
                begin
                    L.Add('am:' + L.SuiteRow(Suite));
                end;
            }
        }
    }

    procedure SetCaller(App: Text[30]; HashValue: Text[30])
    begin
        CallerApp := App;
        CallerHash := HashValue;
    end;

    var
        L: Codeunit "LT XSE Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (the skipped-suite shape reduced to a Language element in element form, which has AutoUpdate = true) is under test.
xmlport 72981 "LT XSE ElemUpd"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XSE Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XSE Suite";
                    begin
                        L.Add('code:' + L.SuiteRow(Suite));
                        Other.SetRange(Code, Suite.Code);
                        if Other.FindFirst() then
                            if Other.AppId = CallerApp then
                                if Other.Hash = CallerHash then begin
                                    Skipped.Add(Suite.Code);
                                    currXMLport.Skip();
                                end else
                                    Other.Delete()
                            else
                                Error('Suite %1 belongs to another app.', Suite.Code);
                        Suite.AppId := CallerApp;
                        Suite.Hash := CallerHash;
                    end;
                }
                fieldattribute(Description; Suite.Description) { Occurrence = Optional; }
                tableelement(SuiteLang; "LT XSE Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';
                    AutoUpdate = true;
                    fieldelement(Tag; SuiteLang.Tag)
                    {
                        trigger OnAfterAssignField()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                        end;
                    }
                    textelement(LangValidation)
                    {
                        XmlName = 'Validation';
                        MinOccurs = Zero;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lv:' + SuiteLang.SuiteCode + '/' + LangValidation);
                            SuiteLang.Validation := UpperCase(LangValidation) = 'TRUE';
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('li:' + Suite.Code);
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    begin
                        L.Add('lb:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnAfterInsertRecord()
                    begin
                        L.Add('la:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag);
                    end;

                    trigger OnBeforeModifyRecord()
                    begin
                        L.Add('lm:' + SuiteLang.SuiteCode + '/' + SuiteLang.Tag + '/' + Format(SuiteLang.Validation));
                    end;
                }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.SuiteRow(Suite));
                    if Skipped.Contains(Suite.Code) then
                        currXMLport.Skip();
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.SuiteRow(Suite));
                end;

                trigger OnAfterModifyRecord()
                begin
                    L.Add('am:' + L.SuiteRow(Suite));
                end;
            }
        }
    }

    procedure SetCaller(App: Text[30]; HashValue: Text[30])
    begin
        CallerApp := App;
        CallerHash := HashValue;
    end;

    var
        L: Codeunit "LT XSE Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

codeunit 72982 "LT XmlPort Skip Element Rows"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure Source(Xml: Text; var TempBlob: Codeunit "Temp Blob"; var InS: InStream)
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Xml);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
    end;

    local procedure WipeSuites()
    var
        Suite: Record "LT XSE Suite";
        Lang: Record "LT XSE Lang";
        Line: Record "LT XSE Line";
        Eval: Record "LT XSE Eval";
        Log: Codeunit "LT XSE Log";
    begin
        Suite.DeleteAll();
        Lang.DeleteAll();
        Line.DeleteAll();
        Eval.DeleteAll();
        Log.Take();
    end;

    local procedure SuiteRows(): Text
    var
        Suite: Record "LT XSE Suite";
        Lang: Record "LT XSE Lang";
        Line: Record "LT XSE Line";
        Eval: Record "LT XSE Eval";
        Log: Codeunit "LT XSE Log";
        Txt: Text;
    begin
        if Suite.FindSet() then
            repeat
                Txt += 'S' + Log.SuiteRow(Suite) + ';';
            until Suite.Next() = 0;
        if Lang.FindSet() then
            repeat
                Txt += 'L' + Lang.SuiteCode + '/' + Lang.Tag + '/' + Format(Lang.Validation) + ';';
            until Lang.Next() = 0;
        if Line.FindSet() then
            repeat
                Txt += 'N' + Line.SuiteCode + '/' + Format(Line.LineNo) + '/' + Format(Line.Cu) + ';';
            until Line.Next() = 0;
        if Eval.FindSet() then
            repeat
                Txt += 'E' + Eval.SuiteCode + '/' + Format(Eval.LineNo) + '/' + Eval.Name + ';';
            until Eval.Next() = 0;
        exit(Txt);
    end;

    local procedure RunElemLog(App: Text[30]; HashValue: Text[30]; SkipChildren: Boolean; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XSE ElemLog";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSkipChildren(SkipChildren);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    local procedure RunTemp(App: Text[30]; HashValue: Text[30]; Xml: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XSE ElemTemp";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
        exit(Imp.TempRows());
    end;

    local procedure RunRepl(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XSE ElemRepl";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    local procedure RunUpd(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XSE ElemUpd";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    // Skipped suite (same app, same hash): which child triggers run below the element-form rows whose OnAfterInitRecord calls Skip.
    [Test]
    procedure SkipElem_TriggersLog()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Observer.Observe('trace_first', Log.Take());
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db" Validation="true"><Language><Tag>en</Tag><Validation>true</Validation></Language><Line><Cu>6</Cu><Note>n6</Note><Evaluator><Name>e1</Name></Evaluator></Line><Line><Cu>8</Cu></Line></Suite><Suite Code="B"><Language><Tag>fr</Tag><Validation>true</Validation></Language><Line><Cu>7</Cu><Note>n7</Note><Evaluator><Name>e2</Name></Evaluator></Line></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;ni:A;nc:A/5;nb:A/10000/5;na:A/10000/5;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///Yes/0;li:A;ni:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/fr;lv:B/true;lb:B/fr;la:B/fr;ni:B;nc:B/7;nt:B/n7;nb:B/10000/7;na:B/10000/7;ei:B;en:B/10000/e2;eb:B/10000/e2;ea:B/10000/e2;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LB/fr/Yes;NA/10000/5;NB/10000/7;EB/10000/e2;');
        Observer.Verify();
    end;

    // Skipped suite with a suite-level Evaluator element (a linked child with a SourceTableView const).
    [Test]
    procedure SkipElem_SuiteEvaluator()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag></Language><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A"><Evaluator><Name>e0</Name></Evaluator><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A////No/0;si:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LA/en/No;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite whose Language row key (A, en) is already stored.
    [Test]
    procedure SkipElem_LangKeyStored()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag></Language><Line><Cu>5</Cu></Line></Suite></Root>');
        Observer.Observe('trace_first', Log.Take());
        Observer.Observe('rows_first', SuiteRows());
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>en</Tag><Validation>true</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Language><Tag>en</Tag></Language><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lb:A/en;la:A/en;ni:A;nc:A/5;nb:A/10000/5;na:A/10000/5;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;');
        Observer.Expect('rows_first', 'SA/da/app1/h1/No/7;LA/en/No;NA/10000/5;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/en;lb:B/en;la:B/en;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LA/en/No;LB/en/No;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite K is new and stored; each of its element-form child rows calls Skip in OnAfterInitRecord. Which child triggers still run; a suite B follows.
    [Test]
    procedure StoredSuite_ElemChildInitSkip()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', true, '<Root><Suite Code="K" Description="dk"><Language><Tag>en</Tag><Validation>true</Validation></Language><Evaluator><Name>e0</Name></Evaluator><Line><Cu>6</Cu><Note>n6</Note><Evaluator><Name>e1</Name></Evaluator></Line><Line><Cu>8</Cu></Line></Suite><Suite Code="B"><Language><Tag>fr</Tag></Language><Line><Cu>7</Cu><Evaluator><Name>e2</Name></Evaluator></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:K////No/0;bi:K/dk/app1/h1/No/0;li:K;si:K;ni:K;ni:K;bm:K/dk/app1/h1/No/7;am:K/dk/app1/h1/No/7;code:B////No/0;bi:B//app1/h1/No/0;li:B;ni:B;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SB//app1/h1/No/7;SK/dk/app1/h1/No/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with an element-form Language row that has UseTemporary = true.
    [Test]
    procedure SkipElem_TempLang()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Observer.Observe('temp_first', RunTemp('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag></Language></Suite></Root>'));
        Observer.Observe('trace_first', Log.Take());
        Observer.Observe('rows_first', SuiteRows());
        Commit();
        asserterror begin
            Observer.Observe('temp', RunTemp('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language><Tag>fr</Tag><Validation>true</Validation></Language></Suite><Suite Code="B"><Language><Tag>de</Tag></Language></Suite></Root>'));
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('temp_first', 'TA/en/No;');
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lb:A/en;la:A/en;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;');
        Observer.Expect('rows_first', 'SA/da/app1/h1/No/7;');
        Observer.Expect('temp', 'TB/de/No;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/de;lb:B/de;la:B/de;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with an element-form Language row that has AutoReplace = true; the Language key is new.
    [Test]
    procedure SkipElem_ReplLang_NewKey()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunRepl('app1', 'h1', '<Root><Suite Code="A" Description="da"/></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunRepl('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language><Tag>fr</Tag><Validation>true</Validation></Language></Suite><Suite Code="B"><Language><Tag>de</Tag></Language></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/de;lb:B/de;la:B/de;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LB/de/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with an element-form Language row that has AutoReplace = true; the Language key (A, en) is stored.
    [Test]
    procedure SkipElem_ReplLang_StoredKey()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunRepl('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag></Language></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunRepl('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language><Tag>en</Tag><Validation>true</Validation></Language></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;LA/en/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with an element-form Language row that has AutoUpdate = true; the Language key is new.
    [Test]
    procedure SkipElem_UpdLang_NewKey()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunUpd('app1', 'h1', '<Root><Suite Code="A" Description="da"/></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunUpd('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language><Tag>fr</Tag><Validation>true</Validation></Language></Suite><Suite Code="B"><Language><Tag>de</Tag></Language></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/de;lb:B/de;la:B/de;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LB/de/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with an element-form Language row that has AutoUpdate = true; the Language key (A, en) is stored.
    [Test]
    procedure SkipElem_UpdLang_StoredKey()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunUpd('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag></Language></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunUpd('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language><Tag>en</Tag><Validation>true</Validation></Language></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;LA/en/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the fieldelement trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.Break(); a suite B follows.
    [Test]
    procedure SkipElem_LangTagBreak()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>brk</Tag></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite not skipped (fresh import): the same trigger calls currXMLport.Break(); a suite B follows.
    [Test]
    procedure FreshElem_LangTagBreak()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>brk</Tag></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/brk;lb:A/brk;la:A/brk;ni:A;nc:A/6;nb:A/10000/6;na:A/10000/6;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LA/brk/No;NA/10000/6;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the textelement trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.Break(); a suite B follows.
    [Test]
    procedure SkipElem_LangValidationBreak()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>en</Tag><Validation>brk</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite not skipped (fresh import): the same trigger calls currXMLport.Break(); a suite B follows.
    [Test]
    procedure FreshElem_LangValidationBreak()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag><Validation>brk</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lv:A/brk;lb:A/en;la:A/en;ni:A;nc:A/6;nb:A/10000/6;na:A/10000/6;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LA/en/No;NA/10000/6;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the fieldelement trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.BreakUnbound(); a suite B follows.
    [Test]
    procedure SkipElem_LangTagBreakUnbound()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>bu</Tag></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite not skipped (fresh import): the same trigger calls currXMLport.BreakUnbound(); a suite B follows.
    [Test]
    procedure FreshElem_LangTagBreakUnbound()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>bu</Tag></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/bu;lb:A/bu;la:A/bu;ni:A;nc:A/6;nb:A/10000/6;na:A/10000/6;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LA/bu/No;NA/10000/6;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the textelement trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.BreakUnbound(); a suite B follows.
    [Test]
    procedure SkipElem_LangValidationBreakUnbound()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>en</Tag><Validation>bu</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite not skipped (fresh import): the same trigger calls currXMLport.BreakUnbound(); a suite B follows.
    [Test]
    procedure FreshElem_LangValidationBreakUnbound()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag><Validation>bu</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lv:A/bu;lb:A/en;la:A/en;ni:A;nc:A/6;nb:A/10000/6;na:A/10000/6;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LA/en/No;NA/10000/6;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the fieldelement trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.Quit(); a suite B follows.
    [Test]
    procedure SkipElem_LangTagQuit()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>quit</Tag></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite not skipped (fresh import): the same trigger calls currXMLport.Quit(); a suite B follows.
    [Test]
    procedure FreshElem_LangTagQuit()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>quit</Tag></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/quit;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the textelement trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.Quit(); a suite B follows.
    [Test]
    procedure SkipElem_LangValidationQuit()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Line><Cu>5</Cu></Line></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="db"><Language><Tag>en</Tag><Validation>quit</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Suite not skipped (fresh import): the same trigger calls currXMLport.Quit(); a suite B follows.
    [Test]
    procedure FreshElem_LangValidationQuit()
    var
        Log: Codeunit "LT XSE Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunElemLog('app1', 'h1', false, '<Root><Suite Code="A" Description="da"><Language><Tag>en</Tag><Validation>quit</Validation></Language><Line><Cu>6</Cu></Line></Suite><Suite Code="B"><Line><Cu>7</Cu></Line></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lv:A/quit;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;
}
