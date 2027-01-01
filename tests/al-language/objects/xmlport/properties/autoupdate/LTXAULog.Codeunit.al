// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-autoupdate-property
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160), Temp Blob (Base Application); own tables 72915-72921, xmlports 72922-72929, 72932 and 72968-72972, log 72930, test codeunit 72931
// Probe: observe probe; every literal asserted below is what the corpus CI service tiers produced.
// Facts: an XmlPort import into a row that already exists, where triggers assign fields of the row:
//   - AutoUpdate = true, an OnAfterAssignField of the key field, of a carried field, an OnAfterAssignVariable of a text element, and an
//     OnAfterInitRecord, each assigning a field: which value the stored row ends with, for a field the document carries or not;
//     what Rec holds inside the trigger (the fresh or the stored values) and inside OnBeforeModifyRecord (the merged row or not);
//   - AutoUpdate = true on a parent with a linked child table element (the parent is stored again after its child rows);
//   - no AutoUpdate or AutoReplace: a parent stored before its linked child rows and stored again after them, when a child trigger
//     changed the parent's record variable, or the child table's OnInsert changed the stored parent row;
//   - the shape of an import of a suite with an OnAfterAssignField on its key attribute that looks the row up, skips it, deletes it or
//     raises, and assigns two other fields; a text attribute that assigns a field; linked child and grandchild table elements
//     with Skip in OnAfterInitRecord and a line number set in OnBeforeInsertRecord; a linked child with a SourceTableView.
//   - the same suite shape with a log in every child trigger (xmlports 72968-72972): a child row whose OnAfterInitRecord calls Skip
//     (below a skipped suite, or below a stored one) runs no other trigger: not its attribute triggers (OnAfterAssignVariable,
//     OnAfterAssignField), not its OnBeforeInsertRecord or OnAfterInsertRecord, and no trigger of its own child rows; the row is not
//     stored. The same holds for a Language child whose key is already stored, with UseTemporary (the temporary table gets no row),
//     with AutoReplace and with AutoUpdate (new key and stored key); a currXMLport.Break, BreakUnbound or Quit in the text attribute
//     trigger of such a row never runs, so the next suite is imported. Below a suite that is not skipped, Break and BreakUnbound
//     in that trigger change nothing visible; Quit ends the import after the suite row is stored, without an error.
// BC versions: 29 (27 and 28 by CI)

table 72915 "LT XAU Par"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Stamp; Text[30]) { }
        field(4; Extra; Text[30]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

table 72916 "LT XAU Chi"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
        field(3; Note; Text[30]) { }
    }

    keys { key(PK; Id) { Clustered = true; } }
}

// A child table whose OnInsert changes the stored parent row through a record variable of its own.
table 72917 "LT XAU ChiW"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Integer) { }
        field(2; ParentId; Integer) { }
    }

    keys { key(PK; Id) { Clustered = true; } }

    trigger OnInsert()
    var
        P: Record "LT XAU Par";
    begin
        if P.Get(ParentId) then begin
            P.Stamp := 'db';
            P.Modify();
        end;
    end;
}

table 72918 "LT XAU Suite"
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

table 72919 "LT XAU Lang"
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

table 72920 "LT XAU Line"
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

table 72921 "LT XAU Eval"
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

codeunit 72930 "LT XAU Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ';';
    end;

    procedure Row(P: Record "LT XAU Par"): Text
    begin
        exit(Format(P.Id) + '/' + P.Name + '/' + P.Stamp + '/' + P.Extra);
    end;

    procedure SuiteRow(S: Record "LT XAU Suite"): Text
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

// AutoUpdate, OnAfterAssignField of the key field assigns a field the document never carries.
xmlport 72922 "LT XAU KeyTrig"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';
                AutoUpdate = true;

                fieldelement(Id; Par.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        L.Add('tr:' + L.Row(Par));
                        Par.Stamp := 'trig';
                    end;
                }
                fieldelement(Name; Par.Name) { MinOccurs = Zero; }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.Row(Par));
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;

                trigger OnAfterModifyRecord()
                begin
                    L.Add('am:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// AutoUpdate, OnAfterAssignField of a carried field assigns that field and a field the document never carries.
xmlport 72923 "LT XAU FieldTrig"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';
                AutoUpdate = true;

                fieldelement(Id; Par.Id) { }
                fieldelement(Name; Par.Name)
                {
                    trigger OnAfterAssignField()
                    begin
                        L.Add('tr:' + L.Row(Par));
                        Par.Name := Par.Name + '!';
                        Par.Stamp := 'trig';
                    end;
                }

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// AutoUpdate, OnAfterAssignVariable of a text element assigns a field.
xmlport 72924 "LT XAU TextTrig"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';
                AutoUpdate = true;

                fieldelement(Id; Par.Id) { }
                textelement(Flg)
                {
                    MinOccurs = Zero;

                    trigger OnAfterAssignVariable()
                    begin
                        L.Add('tr:' + L.Row(Par));
                        Par.Stamp := Flg;
                    end;
                }

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// AutoUpdate, OnAfterInitRecord assigns a field the document never carries.
xmlport 72925 "LT XAU InitTrig"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';
                AutoUpdate = true;

                fieldelement(Id; Par.Id) { }
                fieldelement(Name; Par.Name) { MinOccurs = Zero; }

                trigger OnAfterInitRecord()
                begin
                    L.Add('init:' + L.Row(Par));
                    Par.Extra := 'init';
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// AutoUpdate on a parent with an OnAfterAssignField of the key and a linked child table element.
xmlport 72926 "LT XAU NestUpd"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';
                AutoUpdate = true;

                fieldelement(Id; Par.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Par.Stamp := 'trig';
                    end;
                }
                fieldelement(Name; Par.Name) { MinOccurs = Zero; }
                tableelement(Chi; "LT XAU Chi")
                {
                    XmlName = 'C';
                    LinkTable = Par;
                    LinkFields = ParentId = field(Id);
                    MinOccurs = Zero;

                    fieldelement(CId; Chi.Id) { }
                    fieldelement(Note; Chi.Note) { }
                }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.Row(Par));
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// No AutoUpdate or AutoReplace: OnAfterAssignField of the key field assigns a field; the parent is stored before its linked
// child rows and again after them.
xmlport 72932 "LT XAU Again"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';

                fieldelement(Id; Par.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        L.Add('tr:' + L.Row(Par));
                        Par.Stamp := 'trig';
                    end;
                }
                fieldelement(Name; Par.Name) { }
                tableelement(Chi; "LT XAU Chi")
                {
                    XmlName = 'C';
                    LinkTable = Par;
                    LinkFields = ParentId = field(Id);
                    MinOccurs = Zero;

                    fieldelement(CId; Chi.Id) { }
                    fieldelement(Note; Chi.Note) { }
                }

                trigger OnBeforeInsertRecord()
                begin
                    L.Add('bi:' + L.Row(Par));
                end;

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;

                trigger OnAfterModifyRecord()
                begin
                    L.Add('am:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// No AutoUpdate or AutoReplace: a child trigger changes the parent's record variable between its two saves.
xmlport 72927 "LT XAU Stale"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';

                fieldelement(Id; Par.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Par.Stamp := 'trig';
                    end;
                }
                fieldelement(Name; Par.Name) { }
                tableelement(Chi; "LT XAU Chi")
                {
                    XmlName = 'C';
                    LinkTable = Par;
                    LinkFields = ParentId = field(Id);
                    MinOccurs = Zero;

                    fieldelement(CId; Chi.Id) { }

                    trigger OnAfterInitRecord()
                    begin
                        Par.Extra := 'child';
                    end;
                }

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// No AutoUpdate or AutoReplace: the child table's OnInsert changes the stored parent row between its two saves.
xmlport 72928 "LT XAU StaleDb"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Par; "LT XAU Par")
            {
                XmlName = 'P';

                fieldelement(Id; Par.Id)
                {
                    trigger OnAfterAssignField()
                    begin
                        Par.Extra := 'trig';
                    end;
                }
                fieldelement(Name; Par.Name) { }
                tableelement(Chi; "LT XAU ChiW")
                {
                    XmlName = 'C';
                    LinkTable = Par;
                    LinkFields = ParentId = field(Id);
                    MinOccurs = Zero;

                    fieldelement(CId; Chi.Id) { }
                }

                trigger OnBeforeModifyRecord()
                begin
                    L.Add('bm:' + L.Row(Par));
                end;
            }
        }
    }

    var
        L: Codeunit "LT XAU Log";
}

// A suite import: the key attribute's OnAfterAssignField looks the row up, skips it, deletes it or raises, and assigns two fields.
xmlport 72929 "LT XAU Suite"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XAU Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XAU Suite";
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
                tableelement(SuiteLang; "LT XAU Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';

                    textattribute(LangTag)
                    {
                        XmlName = 'Tag';
                        Occurrence = Required;

                        trigger OnAfterAssignVariable()
                        begin
                            SuiteLang.Tag := LangTag;
                        end;
                    }
                    textattribute(LangValidation)
                    {
                        XmlName = 'Validation';
                        Occurrence = Optional;

                        trigger OnAfterAssignVariable()
                        begin
                            SuiteLang.Validation := UpperCase(LangValidation) = 'TRUE';
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;
                }
                tableelement(SuiteEval; "LT XAU Eval")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Evaluator';
                    SourceTableView = where(LineNo = const(0));

                    fieldattribute(Name; SuiteEval.Name) { Occurrence = Required; }

                    trigger OnAfterInitRecord()
                    begin
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;
                }
                tableelement(Line; "LT XAU Line")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Line';

                    fieldattribute(Cu; Line.Cu) { Occurrence = Required; }
                    tableelement(LineEval; "LT XAU Eval")
                    {
                        LinkTable = Line;
                        LinkFields = SuiteCode = field(SuiteCode), LineNo = field(LineNo);
                        MinOccurs = Zero;
                        XmlName = 'Evaluator';

                        fieldattribute(Name; LineEval.Name) { Occurrence = Required; }

                        trigger OnAfterInitRecord()
                        begin
                            if Skipped.Contains(Suite.Code) then
                                currXMLport.Skip();
                        end;

                        trigger OnBeforeInsertRecord()
                        begin
                            LineEval.LineNo := Line.LineNo;
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    var
                        Last: Record "LT XAU Line";
                    begin
                        Last.SetRange(SuiteCode, Suite.Code);
                        if Last.FindLast() then;
                        Line.LineNo := Last.LineNo + 10000;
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
        L: Codeunit "LT XAU Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (the skipped-suite shape of xmlport 72929 with logging in every child trigger, and flow calls chosen by the Tag value) is under test.
xmlport 72968 "LT XAU ChildLog"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XAU Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XAU Suite";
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
                tableelement(SuiteLang; "LT XAU Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';

                    textattribute(LangTag)
                    {
                        XmlName = 'Tag';
                        Occurrence = Required;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + LangTag);
                            SuiteLang.Tag := LangTag;
                            case LangTag of
                                'brk':
                                    currXMLport.Break();
                                'bu':
                                    currXMLport.BreakUnbound();
                                'quit':
                                    currXMLport.Quit();
                            end;
                        end;
                    }
                    textattribute(LangValidation)
                    {
                        XmlName = 'Validation';
                        Occurrence = Optional;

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
                }
                tableelement(SuiteEval; "LT XAU Eval")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Evaluator';
                    SourceTableView = where(LineNo = const(0));

                    fieldattribute(Name; SuiteEval.Name)
                    {
                        Occurrence = Required;

                        trigger OnAfterAssignField()
                        begin
                            L.Add('sn:' + SuiteEval.SuiteCode + '/' + SuiteEval.Name);
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('si:' + Suite.Code);
                        if Skipped.Contains(Suite.Code) then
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
                tableelement(Line; "LT XAU Line")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Line';

                    fieldattribute(Cu; Line.Cu)
                    {
                        Occurrence = Required;

                        trigger OnAfterAssignField()
                        begin
                            L.Add('nc:' + Line.SuiteCode + '/' + Format(Line.Cu));
                        end;
                    }
                    tableelement(LineEval; "LT XAU Eval")
                    {
                        LinkTable = Line;
                        LinkFields = SuiteCode = field(SuiteCode), LineNo = field(LineNo);
                        MinOccurs = Zero;
                        XmlName = 'Evaluator';

                        fieldattribute(Name; LineEval.Name)
                        {
                            Occurrence = Required;

                            trigger OnAfterAssignField()
                            begin
                                L.Add('en:' + LineEval.SuiteCode + '/' + Format(LineEval.LineNo) + '/' + LineEval.Name);
                            end;
                        }

                        trigger OnAfterInitRecord()
                        begin
                            L.Add('ei:' + Suite.Code);
                            if Skipped.Contains(Suite.Code) then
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
                        if Skipped.Contains(Suite.Code) then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    var
                        Last: Record "LT XAU Line";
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

    var
        L: Codeunit "LT XAU Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (the skipped-suite shape of xmlport 72929 reduced to the Language element, which has UseTemporary = true) is under test.
xmlport 72969 "LT XAU TempLang"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XAU Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XAU Suite";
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
                tableelement(SuiteLang; "LT XAU Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';
                    UseTemporary = true;

                    textattribute(LangTag)
                    {
                        XmlName = 'Tag';
                        Occurrence = Required;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + LangTag);
                            SuiteLang.Tag := LangTag;
                        end;
                    }
                    textattribute(LangValidation)
                    {
                        XmlName = 'Validation';
                        Occurrence = Optional;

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
        L: Codeunit "LT XAU Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (the skipped-suite shape of xmlport 72929 reduced to the Language element, which has AutoReplace = true) is under test.
xmlport 72970 "LT XAU ReplLang"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XAU Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XAU Suite";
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
                tableelement(SuiteLang; "LT XAU Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';
                    AutoReplace = true;

                    textattribute(LangTag)
                    {
                        XmlName = 'Tag';
                        Occurrence = Required;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + LangTag);
                            SuiteLang.Tag := LangTag;
                        end;
                    }
                    textattribute(LangValidation)
                    {
                        XmlName = 'Validation';
                        Occurrence = Optional;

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
        L: Codeunit "LT XAU Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (the skipped-suite shape of xmlport 72929 reduced to the Language element, which has AutoUpdate = true) is under test.
xmlport 72971 "LT XAU UpdLang"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XAU Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XAU Suite";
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
                tableelement(SuiteLang; "LT XAU Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';
                    AutoUpdate = true;

                    textattribute(LangTag)
                    {
                        XmlName = 'Tag';
                        Occurrence = Required;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + LangTag);
                            SuiteLang.Tag := LangTag;
                        end;
                    }
                    textattribute(LangValidation)
                    {
                        XmlName = 'Validation';
                        Occurrence = Optional;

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
        L: Codeunit "LT XAU Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}

// local object: its schema (xmlport 72968 where the child rows of suite K call Skip in OnAfterInitRecord while suite K itself is stored) is under test.
xmlport 72972 "LT XAU ChildSkip"
{
    Direction = Import;
    Format = Xml;
    Encoding = UTF8;
    UseRequestPage = false;

    schema
    {
        textelement(Root)
        {
            tableelement(Suite; "LT XAU Suite")
            {
                MaxOccurs = Unbounded;
                XmlName = 'Suite';

                fieldattribute(Code; Suite.Code)
                {
                    Occurrence = Required;

                    trigger OnAfterAssignField()
                    var
                        Other: Record "LT XAU Suite";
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
                tableelement(SuiteLang; "LT XAU Lang")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Language';

                    textattribute(LangTag)
                    {
                        XmlName = 'Tag';
                        Occurrence = Required;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lt:' + SuiteLang.SuiteCode + '/' + LangTag);
                            SuiteLang.Tag := LangTag;
                            case LangTag of
                                'brk':
                                    currXMLport.Break();
                                'bu':
                                    currXMLport.BreakUnbound();
                                'quit':
                                    currXMLport.Quit();
                            end;
                        end;
                    }
                    textattribute(LangValidation)
                    {
                        XmlName = 'Validation';
                        Occurrence = Optional;

                        trigger OnAfterAssignVariable()
                        begin
                            L.Add('lv:' + SuiteLang.SuiteCode + '/' + LangValidation);
                            SuiteLang.Validation := UpperCase(LangValidation) = 'TRUE';
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('li:' + Suite.Code);
                        if Suite.Code = 'K' then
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
                tableelement(SuiteEval; "LT XAU Eval")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Evaluator';
                    SourceTableView = where(LineNo = const(0));

                    fieldattribute(Name; SuiteEval.Name)
                    {
                        Occurrence = Required;

                        trigger OnAfterAssignField()
                        begin
                            L.Add('sn:' + SuiteEval.SuiteCode + '/' + SuiteEval.Name);
                        end;
                    }

                    trigger OnAfterInitRecord()
                    begin
                        L.Add('si:' + Suite.Code);
                        if Suite.Code = 'K' then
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
                tableelement(Line; "LT XAU Line")
                {
                    LinkTable = Suite;
                    LinkFields = SuiteCode = field(Code);
                    MinOccurs = Zero;
                    XmlName = 'Line';

                    fieldattribute(Cu; Line.Cu)
                    {
                        Occurrence = Required;

                        trigger OnAfterAssignField()
                        begin
                            L.Add('nc:' + Line.SuiteCode + '/' + Format(Line.Cu));
                        end;
                    }
                    tableelement(LineEval; "LT XAU Eval")
                    {
                        LinkTable = Line;
                        LinkFields = SuiteCode = field(SuiteCode), LineNo = field(LineNo);
                        MinOccurs = Zero;
                        XmlName = 'Evaluator';

                        fieldattribute(Name; LineEval.Name)
                        {
                            Occurrence = Required;

                            trigger OnAfterAssignField()
                            begin
                                L.Add('en:' + LineEval.SuiteCode + '/' + Format(LineEval.LineNo) + '/' + LineEval.Name);
                            end;
                        }

                        trigger OnAfterInitRecord()
                        begin
                            L.Add('ei:' + Suite.Code);
                            if Suite.Code = 'K' then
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
                        if Suite.Code = 'K' then
                            currXMLport.Skip();
                    end;

                    trigger OnBeforeInsertRecord()
                    var
                        Last: Record "LT XAU Line";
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

    var
        L: Codeunit "LT XAU Log";
        Skipped: List of [Code[20]];
        CallerApp: Text[30];
        CallerHash: Text[30];
}


codeunit 72931 "LT XmlPort AutoUpdate Assign"
{
    Subtype = Test;
    TestPermissions = Disabled;

    local procedure SeedPar()
    var
        Par: Record "LT XAU Par";
        Chi: Record "LT XAU Chi";
        ChiW: Record "LT XAU ChiW";
        Log: Codeunit "LT XAU Log";
    begin
        Par.DeleteAll();
        Chi.DeleteAll();
        ChiW.DeleteAll();
        Par.Id := 1;
        Par.Name := 'old';
        Par.Stamp := 's0';
        Par.Extra := 'e0';
        Par.Insert();
        Log.Take();
    end;

    local procedure Source(Xml: Text; var TempBlob: Codeunit "Temp Blob"; var InS: InStream)
    var
        OutS: OutStream;
    begin
        TempBlob.CreateOutStream(OutS, TextEncoding::UTF8);
        OutS.WriteText(Xml);
        TempBlob.CreateInStream(InS, TextEncoding::UTF8);
    end;

    local procedure RunPort(XmlportId: Integer; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Xmlport.Import(XmlportId, InS);
    end;

    local procedure ParRows(): Text
    var
        Par: Record "LT XAU Par";
        Chi: Record "LT XAU Chi";
        ChiW: Record "LT XAU ChiW";
        Log: Codeunit "LT XAU Log";
        Txt: Text;
    begin
        if Par.FindSet() then
            repeat
                Txt += 'P' + Log.Row(Par) + ';';
            until Par.Next() = 0;
        if Chi.FindSet() then
            repeat
                Txt += 'C' + Format(Chi.Id) + '/' + Format(Chi.ParentId) + '/' + Chi.Note + ';';
            until Chi.Next() = 0;
        if ChiW.FindSet() then
            repeat
                Txt += 'W' + Format(ChiW.Id) + '/' + Format(ChiW.ParentId) + ';';
            until ChiW.Next() = 0;
        exit(Txt);
    end;

    local procedure WipeSuites()
    var
        Suite: Record "LT XAU Suite";
        Lang: Record "LT XAU Lang";
        Line: Record "LT XAU Line";
        Eval: Record "LT XAU Eval";
        Log: Codeunit "LT XAU Log";
    begin
        Suite.DeleteAll();
        Lang.DeleteAll();
        Line.DeleteAll();
        Eval.DeleteAll();
        Log.Take();
    end;

    local procedure RunSuite(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XAU Suite";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    local procedure SuiteRows(): Text
    var
        Suite: Record "LT XAU Suite";
        Lang: Record "LT XAU Lang";
        Line: Record "LT XAU Line";
        Eval: Record "LT XAU Eval";
        Log: Codeunit "LT XAU Log";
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

    [Test]
    procedure KeyTrig_Existing_NameCarried()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU KeyTrig", '<Root><P><Id>1</Id><Name>new</Name></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'tr:1///;bm:1/new/s0/e0;am:1/new/s0/e0;');
        Observer.Expect('rows', 'P1/new/s0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure KeyTrig_Existing_NameAbsent()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU KeyTrig", '<Root><P><Id>1</Id></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'tr:1///;bm:1/old/s0/e0;am:1/old/s0/e0;');
        Observer.Expect('rows', 'P1/old/s0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure KeyTrig_NewRow()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU KeyTrig", '<Root><P><Id>2</Id><Name>new</Name></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'tr:2///;bi:2/new/trig/;');
        Observer.Expect('rows', 'P1/old/s0/e0;P2/new/trig/;');
        Observer.Verify();
    end;

    [Test]
    procedure FieldTrig_Existing()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU FieldTrig", '<Root><P><Id>1</Id><Name>new</Name></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'tr:1/new//;bm:1/new!/s0/e0;');
        Observer.Expect('rows', 'P1/new!/s0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure TextTrig_Existing()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU TextTrig", '<Root><P><Id>1</Id><Flg>f</Flg></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'tr:1///;bm:1/old/s0/e0;');
        Observer.Expect('rows', 'P1/old/s0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure InitTrig_Existing_NameCarried()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU InitTrig", '<Root><P><Id>1</Id><Name>new</Name></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'init:0///;bm:1/new/s0/e0;');
        Observer.Expect('rows', 'P1/new/s0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure InitTrig_Existing_NameAbsent()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU InitTrig", '<Root><P><Id>1</Id></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'init:0///;bm:1/old/s0/e0;');
        Observer.Expect('rows', 'P1/old/s0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure NestUpd_Existing_WithChild()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU NestUpd", '<Root><P><Id>1</Id><Name>new</Name><C><CId>10</CId><Note>a</Note></C></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'bm:1/new/s0/e0;bm:1/new/s0/e0;');
        Observer.Expect('rows', 'P1/new/s0/e0;C10/1/a;');
        Observer.Verify();
    end;

    [Test]
    procedure NestUpd_NewRow_WithChild()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU NestUpd", '<Root><P><Id>2</Id><Name>new</Name><C><CId>10</CId><Note>a</Note></C></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'bi:2/new/trig/;bm:2/new/trig/;');
        Observer.Expect('rows', 'P1/old/s0/e0;P2/new/trig/;C10/2/a;');
        Observer.Verify();
    end;

    [Test]
    procedure Again_FieldElementTrigger()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU Again", '<Root><P><Id>2</Id><Name>two</Name><C><CId>10</CId><Note>a</Note></C><C><CId>11</CId><Note>b</Note></C></P><P><Id>3</Id><Name>three</Name></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'tr:2///;bi:2/two/trig/;bm:2/two/trig/;am:2/two/trig/;tr:3///;bi:3/three/trig/;');
        Observer.Expect('rows', 'P1/old/s0/e0;P2/two/trig/;P3/three/trig/;C10/2/a;C11/0/b;');
        Observer.Verify();
    end;

    [Test]
    procedure Stale_ChildTriggerSetsParentVariable()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        RunPort(Xmlport::"LT XAU Stale", '<Root><P><Id>2</Id><Name>two</Name><C><CId>10</CId></C></P></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', ParRows());
        Observer.Expect('trace', 'bm:2/two/trig/child;');
        Observer.Expect('rows', 'P1/old/s0/e0;P2/two/trig/child;C10/2/;');
        Observer.Verify();
    end;

    [Test]
    procedure StaleDb_ChildOnInsertChangesStoredParent()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        SeedPar();
        Commit();
        asserterror begin
            RunPort(Xmlport::"LT XAU StaleDb", '<Root><P><Id>2</Id><Name>two</Name><C><CId>10</CId></C></P></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', ParRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'bm:2/two//trig;');
        Observer.Expect('rows', 'P1/old/s0/e0;P2/two//trig;W10/2;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    [Test]
    procedure Suite_Fresh()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunSuite('app1', 'h1', '<Root><Suite Code="A" Description="da" Validation="true"><Language Tag="en" Validation="true"/><Line Cu="5"><Evaluator Name="e1"/></Line><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace', 'code:A////No/0;bi:A/da/app1/h1/Yes/0;bm:A/da/app1/h1/Yes/7;am:A/da/app1/h1/Yes/7;code:B////No/0;bi:B//app1/h1/No/0;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/Yes/7;SB//app1/h1/No/7;LA/en/Yes;NA/10000/5;NA/20000/6;NB/10000/7;EA/10000/e1;');
        Observer.Verify();
    end;

    [Test]
    procedure Suite_Fresh_SuiteEvaluator()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunSuite('app1', 'h1', '<Root><Suite Code="A"><Evaluator Name="e0"/><Line Cu="5"/></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace', 'code:A////No/0;bi:A//app1/h1/No/0;bm:A//app1/h1/No/7;am:A//app1/h1/No/7;');
        Observer.Expect('rows', 'SA//app1/h1/No/7;NA/10000/5;EA/0/e0;');
        Observer.Verify();
    end;

    [Test]
    procedure Suite_SameAppSameHash_Skips()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunSuite('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Log.Take();
        RunSuite('app1', 'h1', '<Root><Suite Code="A" Description="db" Validation="true"><Language Tag="en"/><Line Cu="6"><Evaluator Name="e1"/></Line></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///Yes/0;code:B////No/0;bi:B//app1/h1/No/0;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Verify();
    end;

    [Test]
    procedure Suite_SameAppOtherHash_Replaces()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunSuite('app1', 'h1', '<Root><Suite Code="A" Description="da" Validation="true"><Line Cu="5"/></Suite></Root>');
        Log.Take();
        RunSuite('app1', 'h2', '<Root><Suite Code="A" Description="db"><Line Cu="6"/></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace', 'code:A////No/0;bi:A/db/app1/h2/No/0;bm:A/db/app1/h2/No/7;am:A/db/app1/h2/No/7;');
        Observer.Expect('rows', 'SA/db/app1/h2/No/7;NA/10000/5;NA/20000/6;');
        Observer.Verify();
    end;

    [Test]
    procedure Suite_OtherApp_Errors()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunSuite('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Commit();
        Log.Take();
        asserterror RunSuite('app2', 'h1', '<Root><Suite Code="A" Description="db"><Line Cu="6"/></Suite></Root>');
        Observer.ObserveError('error');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('error|text', 'Suite A belongs to another app.');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace', 'code:A////No/0;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;NA/10000/5;');
        Observer.Verify();
    end;

    local procedure RunChildLog(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XAU ChildLog";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    local procedure RunTempLang(App: Text[30]; HashValue: Text[30]; Xml: Text): Text
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XAU TempLang";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
        exit(Imp.TempRows());
    end;

    local procedure RunReplLang(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XAU ReplLang";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    local procedure RunUpdLang(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XAU UpdLang";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    // Skipped suite (same app, same hash): which child triggers run below the rows whose OnAfterInitRecord calls Skip.
    [Test]
    procedure SkipChild_TriggersLog()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Observer.Observe('trace_first', Log.Take());
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="db" Validation="true"><Language Tag="en" Validation="true"/><Line Cu="6"><Evaluator Name="e1"/></Line><Line Cu="8"/></Suite><Suite Code="B"><Language Tag="fr" Validation="true"/><Line Cu="7"><Evaluator Name="e2"/></Line></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;ni:A;nc:A/5;nb:A/10000/5;na:A/10000/5;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///Yes/0;li:A;ni:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/fr;lv:B/true;lb:B/fr;la:B/fr;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;ei:B;en:B/10000/e2;eb:B/10000/e2;ea:B/10000/e2;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LB/fr/Yes;NA/10000/5;NB/10000/7;EB/10000/e2;');
        Observer.Verify();
    end;

    // Skipped suite with a suite-level Evaluator (a linked child with a SourceTableView const).
    [Test]
    procedure SkipChild_SuiteEvaluator()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A"><Evaluator Name="e0"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace', 'code:A////No/0;bi:A////No/0;si:A;ni:A;code:B////No/0;bi:B//app1/h1/No/0;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;NA/10000/5;NB/10000/7;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite whose Language row key (A, en) is already stored.
    [Test]
    procedure SkipChild_LangKeyStored()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="en"/><Line Cu="5"/></Suite></Root>');
        Observer.Observe('trace_first', Log.Take());
        Observer.Observe('rows_first', SuiteRows());
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="en" Validation="true"/><Line Cu="6"/></Suite><Suite Code="B"><Language Tag="en"/><Line Cu="7"/></Suite></Root>');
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

    // Skipped suite with a Language element that has UseTemporary = true.
    [Test]
    procedure SkipChild_TempLang()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Observer.Observe('temp_first', RunTempLang('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="en"/></Suite></Root>'));
        Observer.Observe('trace_first', Log.Take());
        Observer.Observe('rows_first', SuiteRows());
        Commit();
        asserterror begin
            Observer.Observe('temp', RunTempLang('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="fr" Validation="true"/></Suite><Suite Code="B"><Language Tag="de"/></Suite></Root>'));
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

    // Skipped suite with a Language element that has AutoReplace = true; the Language key is new.
    [Test]
    procedure SkipChild_ReplLang_NewKey()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunReplLang('app1', 'h1', '<Root><Suite Code="A" Description="da"/></Root>');
        Observer.Observe('trace_first', Log.Take());
        Commit();
        asserterror begin
            RunReplLang('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="fr" Validation="true"/></Suite><Suite Code="B"><Language Tag="de"/></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/de;lb:B/de;la:B/de;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LB/de/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with a Language element that has AutoReplace = true; the Language key (A, en) is stored.
    [Test]
    procedure SkipChild_ReplLang_StoredKey()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunReplLang('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="en"/></Suite></Root>');
        Observer.Observe('trace_first', Log.Take());
        Observer.Observe('rows_first', SuiteRows());
        Commit();
        asserterror begin
            RunReplLang('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="en" Validation="true"/></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lb:A/en;la:A/en;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;');
        Observer.Expect('rows_first', 'SA/da/app1/h1/No/7;LA/en/No;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;LA/en/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with a Language element that has AutoUpdate = true; the Language key is new.
    [Test]
    procedure SkipChild_UpdLang_NewKey()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunUpdLang('app1', 'h1', '<Root><Suite Code="A" Description="da"/></Root>');
        Observer.Observe('trace_first', Log.Take());
        Commit();
        asserterror begin
            RunUpdLang('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="fr" Validation="true"/></Suite><Suite Code="B"><Language Tag="de"/></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/de;lb:B/de;la:B/de;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;SB//app1/h1/No/7;LB/de/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite with a Language element that has AutoUpdate = true; the Language key (A, en) is stored.
    [Test]
    procedure SkipChild_UpdLang_StoredKey()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunUpdLang('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="en"/></Suite></Root>');
        Observer.Observe('trace_first', Log.Take());
        Observer.Observe('rows_first', SuiteRows());
        Commit();
        asserterror begin
            RunUpdLang('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="en" Validation="true"/></Suite></Root>');
            Observer.Observe('trace', Log.Take());
            Observer.Observe('rows', SuiteRows());
            Error('');
        end;
        Observer.ObserveError('error');
        Observer.Observe('trace_after', Log.Take());
        Observer.Expect('trace_first', 'code:A////No/0;bi:A/da/app1/h1/No/0;li:A;lt:A/en;lb:A/en;la:A/en;bm:A/da/app1/h1/No/7;am:A/da/app1/h1/No/7;');
        Observer.Expect('rows_first', 'SA/da/app1/h1/No/7;LA/en/No;');
        Observer.Expect('trace', 'code:A////No/0;bi:A/db///No/0;li:A;');
        Observer.Expect('rows', 'SA/da/app1/h1/No/7;LA/en/No;');
        Observer.Expect('error|text', '');
        Observer.Expect('error|code', 'Dialog');
        Observer.Expect('trace_after', '');
        Observer.Verify();
    end;

    // Skipped suite: the text attribute trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.Break(); a suite B follows.
    [Test]
    procedure SkipChild_LangTagBreak()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="brk"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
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

    // Suite not skipped (fresh import): the same text attribute trigger calls currXMLport.Break(); a suite B follows.
    [Test]
    procedure FreshChild_LangTagBreak()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="brk"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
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

    // Skipped suite: the text attribute trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.Quit(); a suite B follows.
    [Test]
    procedure SkipChild_LangTagQuit()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="quit"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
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

    // Suite not skipped (fresh import): the same text attribute trigger calls currXMLport.Quit(); a suite B follows.
    [Test]
    procedure FreshChild_LangTagQuit()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="quit"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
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

    // Skipped suite: the text attribute trigger of its Language row (held by the Skip of OnAfterInitRecord) calls currXMLport.BreakUnbound(); a suite B follows.
    [Test]
    procedure SkipChild_LangTagBreakUnbound()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Line Cu="5"/></Suite></Root>');
        Log.Take();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="db"><Language Tag="bu"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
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

    // Suite not skipped (fresh import): the same text attribute trigger calls currXMLport.BreakUnbound(); a suite B follows.
    [Test]
    procedure FreshChild_LangTagBreakUnbound()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        Commit();
        asserterror begin
            RunChildLog('app1', 'h1', '<Root><Suite Code="A" Description="da"><Language Tag="bu"/><Line Cu="6"/></Suite><Suite Code="B"><Line Cu="7"/></Suite></Root>');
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

    local procedure RunChildSkip(App: Text[30]; HashValue: Text[30]; Xml: Text)
    var
        TempBlob: Codeunit "Temp Blob";
        Imp: XmlPort "LT XAU ChildSkip";
        InS: InStream;
    begin
        Source(Xml, TempBlob, InS);
        Imp.SetCaller(App, HashValue);
        Imp.SetSource(InS);
        Imp.Import();
    end;

    // Suite K is new and stored; each of its child rows calls Skip in OnAfterInitRecord. Which child triggers still run; a suite B follows.
    [Test]
    procedure StoredSuite_ChildInitSkip()
    var
        Log: Codeunit "LT XAU Log";
        Observer: Codeunit "Probe Observer";
    begin
        WipeSuites();
        RunChildSkip('app1', 'h1', '<Root><Suite Code="K" Description="dk"><Language Tag="en" Validation="true"/><Evaluator Name="e0"/><Line Cu="6"><Evaluator Name="e1"/></Line><Line Cu="8"/></Suite><Suite Code="B"><Language Tag="fr"/><Line Cu="7"><Evaluator Name="e2"/></Line></Suite></Root>');
        Observer.Observe('trace', Log.Take());
        Observer.Observe('rows', SuiteRows());
        Observer.Expect('trace', 'code:K////No/0;bi:K/dk/app1/h1/No/0;li:K;si:K;ni:K;ni:K;bm:K/dk/app1/h1/No/7;am:K/dk/app1/h1/No/7;code:B////No/0;bi:B//app1/h1/No/0;li:B;lt:B/fr;lb:B/fr;la:B/fr;ni:B;nc:B/7;nb:B/10000/7;na:B/10000/7;ei:B;en:B/10000/e2;eb:B/10000/e2;ea:B/10000/e2;bm:B//app1/h1/No/7;am:B//app1/h1/No/7;');
        Observer.Expect('rows', 'SB//app1/h1/No/7;SK/dk/app1/h1/No/7;LB/fr/No;NB/10000/7;EB/10000/e2;');
        Observer.Verify();
    end;
}
