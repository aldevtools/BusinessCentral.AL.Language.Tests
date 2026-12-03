// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-xmlport-object
// Scope: in-scope
// Fixtures used: self-contained table 74149, SingleInstance log 74150, runner 74151, helper 74152, test codeunit 74153, xmlports 74154 to 74170, subscriber 74171; Probe Observer 69160; Temp Blob of the System Application
// Probe: written against a local BC 29.0.54011.55816 service tier; every literal asserted below is what that tier produced. Other BC versions are checked by the corpus CI matrix.
// Facts: XmlPort import with a namespace prefix (Namespaces = p = 'urn:xp', NamespacePrefix = 'p'), the whole topic after XpPrefixedImport.al (corpus issue 10045): ports with every element prefixed
// and 1, 3 or 7 fields, with element triggers, UseLax, MinOccurs = Zero and an XmlName that differs from the field name; ports with two prefixes (same or other namespaces);
// documents with another root name, an undeclared prefix, an undeclared namespace, a wrong child (prefixed or not), a default namespace inside, incomplete content, and an error after one, two
// and twelve good records. Each import runs inside Codeunit.Run after a Commit with one committed row (S0), so the rows after a failed import show whether the import is rolled back; an in-memory
// trace of the xmlport and table triggers survives the rollback and shows which rows were inserted before the error and whether OnInsert fired.
// BC versions: 27, 28, 29

table 74149 "LT XpW Item"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Code; Code[20]) { }
        field(2; Name; Text[50]) { }
        field(3; Qty; Integer) { }
        field(4; Amount; Decimal) { }
        field(5; Active; Boolean) { }
        field(6; Due; Date) { }
        field(7; Note; Text[30]) { }
    }

    keys
    {
        key(PK; Code) { Clustered = true; }
    }

    trigger OnInsert()
    var
        Log: Codeunit "LT XpW Log";
    begin
        Log.Add('T.OnInsert ' + Code);
    end;
}

codeunit 74150 "LT XpW Log"
{
    SingleInstance = true;

    var
        Trace: List of [Text];
        TheDoc: Text;
        ThePort: Integer;
        TheMode: Integer;
        TheUtf16: Boolean;

    procedure Reset()
    begin
        Clear(Trace);
    end;

    procedure Add(Line: Text)
    begin
        Trace.Add(Line);
    end;

    procedure Dump(): Text
    var
        Line: Text;
        Result: Text;
    begin
        foreach Line in Trace do
            Result += Line + ',';
        exit(Result);
    end;

    procedure Count(Prefix: Text): Integer
    var
        Line: Text;
        N: Integer;
    begin
        foreach Line in Trace do
            if Line.StartsWith(Prefix) then
                N += 1;
        exit(N);
    end;

    procedure Last(): Text
    begin
        if Trace.Count() = 0 then
            exit('');
        exit(Trace.Get(Trace.Count()));
    end;

    procedure Setup(Doc: Text; PortId: Integer; Mode: Integer; Utf16: Boolean)
    begin
        TheDoc := Doc;
        ThePort := PortId;
        TheMode := Mode;
        TheUtf16 := Utf16;
    end;

    procedure Doc(): Text
    begin
        exit(TheDoc);
    end;

    procedure PortId(): Integer
    begin
        exit(ThePort);
    end;

    procedure Mode(): Integer
    begin
        exit(TheMode);
    end;

    procedure Utf16(): Boolean
    begin
        exit(TheUtf16);
    end;
}

codeunit 74151 "LT XpW Runner"
{
    trigger OnRun()
    var
        Log: Codeunit "LT XpW Log";
        TB: Codeunit "Temp Blob";
        OS: OutStream;
        InS: InStream;
        Trig: XmlPort "LT XpW Trig";
        Three: XmlPort "LT XpW Three";
    begin
        if Log.Utf16() then
            TB.CreateOutStream(OS, TextEncoding::UTF16)
        else
            TB.CreateOutStream(OS, TextEncoding::UTF8);
        OS.WriteText(Log.Doc());
        TB.CreateInStream(InS);
        case Log.Mode() of
            1:
                Xmlport.Import(Log.PortId(), InS);
            2:
                begin
                    Trig.SetSource(InS);
                    Trig.Import();
                end;
            3:
                begin
                    Three.SetSource(InS);
                    Three.Import();
                end;
        end;
    end;
}

xmlport 74154 "LT XpW One"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 74155 "LT XpW Three"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 74156 "LT XpW Many"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;
    FormatEvaluate = Xml;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
                fieldelement(Amount; Item.Amount) { NamespacePrefix = 'p'; }
                fieldelement(Active; Item.Active) { NamespacePrefix = 'p'; }
                fieldelement(Due; Item.Due) { NamespacePrefix = 'p'; }
                fieldelement(Note; Item.Note) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 74157 "LT XpW Trig"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';

                fieldelement(Code; Item.Code)
                {
                    NamespacePrefix = 'p';

                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Assign Code=' + Item.Code);
                    end;
                }
                fieldelement(Name; Item.Name)
                {
                    NamespacePrefix = 'p';

                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Assign Name=' + Item.Name);
                    end;
                }
                fieldelement(Qty; Item.Qty)
                {
                    NamespacePrefix = 'p';

                    trigger OnAfterAssignField()
                    begin
                        Log.Add('Assign Qty=' + Format(Item.Qty));
                    end;
                }

                trigger OnAfterInitRecord()
                begin
                    Log.Add('AfterInit');
                end;

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BeforeInsert ' + Item.Code);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AfterInsert ' + Item.Code);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT XpW Log";

    trigger OnPreXmlPort()
    begin
        Log.Add('PreXmlPort');
    end;

    trigger OnPostXmlPort()
    begin
        Log.Add('PostXmlPort');
    end;
}

xmlport 74158 "LT XpW Lax"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;
    UseLax = true;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 74159 "LT XpW Min Zero"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                MinOccurs = Zero;
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; MinOccurs = Zero; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; MinOccurs = Zero; }
            }
        }
    }
}

xmlport 74160 "LT XpW Xml Name"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Wrapper)
        {
            XmlName = 'Items';
            NamespacePrefix = 'p';
            tableelement(Row; "LT XpW Item")
            {
                XmlName = 'Item';
                NamespacePrefix = 'p';
                fieldelement(Id; Row.Code) { XmlName = 'Code'; NamespacePrefix = 'p'; }
                fieldelement(Label; Row.Name) { XmlName = 'Name'; NamespacePrefix = 'p'; }
                fieldelement(Count; Row.Qty) { XmlName = 'Qty'; NamespacePrefix = 'p'; }
            }
        }
    }
}

// Two prefixes bound to the same namespace: root p, item q, Code p, Name q, Qty p.
xmlport 74161 "LT XpW Two Same"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp', q = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'q';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

// Two namespaces, only the last field element in the second one: root p, item p, Code p, Name p, Qty q.
xmlport 74162 "LT XpW Two Last Field"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp', q = 'urn:xq';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'q'; }
            }
        }
    }
}

// Two namespaces, the item and its fields in the second one: root p, item q, Code q, Name q, Qty q.
xmlport 74163 "LT XpW Two Item Ns"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp', q = 'urn:xq';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'q';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'q'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'q'; }
            }
        }
    }
}

// Two namespaces, the root in the second one: root q, item p, Code p, Name p, Qty p.
xmlport 74164 "LT XpW Two Root Ns"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp', q = 'urn:xq';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'q';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

// Two namespaces, one field element in the second one: root p, item p, Code q, Name p, Qty p.
xmlport 74165 "LT XpW Two First Field"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp', q = 'urn:xq';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'q'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

// Fields-only layout with triggers: only the field elements carry the prefix.
xmlport 74166 "LT XpW Fields Only"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            tableelement(Item; "LT XpW Item")
            {
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }

                trigger OnBeforeInsertRecord()
                begin
                    Log.Add('BeforeInsert ' + Item.Code);
                end;

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AfterInsert ' + Item.Code);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT XpW Log";
}

// Attribute layout: root, item and Name prefixed; Code is an unprefixed attribute.
xmlport 74167 "LT XpW Attr Layout"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldattribute(Code; Item.Code) { }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }

                trigger OnAfterInsertRecord()
                begin
                    Log.Add('AfterInsert ' + Item.Code);
                end;
            }
        }
    }

    var
        Log: Codeunit "LT XpW Log";
}

xmlport 74168 "LT XpW Encoding"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;
    Encoding = UTF8;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 74169 "LT XpW Request Page"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }
}

xmlport 74170 "LT XpW Init Trigger"
{
    Format = Xml;
    Direction = Both;
    Namespaces = p = 'urn:xp';
    UseRequestPage = false;

    schema
    {
        textelement(Items)
        {
            NamespacePrefix = 'p';
            tableelement(Item; "LT XpW Item")
            {
                NamespacePrefix = 'p';
                fieldelement(Code; Item.Code) { NamespacePrefix = 'p'; }
                fieldelement(Name; Item.Name) { NamespacePrefix = 'p'; }
                fieldelement(Qty; Item.Qty) { NamespacePrefix = 'p'; }
            }
        }
    }

    var
        Log: Codeunit "LT XpW Log";

    trigger OnInitXmlPort()
    begin
        Log.Add('InitXmlPort');
    end;

    trigger OnPreXmlPort()
    begin
        Log.Add('PreXmlPort');
    end;

    trigger OnPostXmlPort()
    begin
        Log.Add('PostXmlPort');
    end;
}

codeunit 74171 "LT XpW Subs"
{
    [EventSubscriber(ObjectType::Table, Database::"LT XpW Item", 'OnAfterInsertEvent', '', false, false)]
    local procedure OnAfterInsert(var Rec: Record "LT XpW Item")
    var
        Log: Codeunit "LT XpW Log";
    begin
        Log.Add('Sub.AfterInsert ' + Rec.Code);
    end;
}

codeunit 74152 "LT XpW Helper"
{
    procedure Wipe()
    var
        Item: Record "LT XpW Item";
    begin
        Item.DeleteAll();
    end;

    procedure DumpRows(): Text
    var
        Item: Record "LT XpW Item";
        Result: Text;
    begin
        if Item.FindSet() then
            repeat
                Result += Item.Code + '=' + Item.Name + ':' + Format(Item.Qty) + ':' + Format(Item.Amount, 0, 9) + ':' + Format(Item.Active, 0, 9) + ':' + Format(Item.Due, 0, 9) + ':' + Item.Note + ';';
            until Item.Next() = 0;
        exit(Result);
    end;

    // Wipes, commits one row S0, runs the import in Codeunit.Run (mode 1 Xmlport.Import, 2 and 3 a variable with SetSource)
    // and returns the outcome, the rows afterwards (S0 only: the import was rolled back) and the trigger trace.
    procedure ImportRun(PortId: Integer; Mode: Integer; Doc: Text; Utf16: Boolean): Text
    var
        Item: Record "LT XpW Item";
        Log: Codeunit "LT XpW Log";
        Outcome: Text;
    begin
        Item.DeleteAll();
        Item.Code := 'S0';
        Item.Name := 's';
        Item.Insert();
        Commit();
        Log.Reset();
        Log.Setup(Doc, PortId, Mode, Utf16);
        ClearLastError();
        if Codeunit.Run(Codeunit::"LT XpW Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## rows=' + DumpRows() + ' ## trace=' + Log.Dump());
    end;

    // The same import with counts instead of the rows and the trace (for documents with many rows).
    procedure ImportSummary(PortId: Integer; Doc: Text): Text
    var
        Item: Record "LT XpW Item";
        Log: Codeunit "LT XpW Log";
        Outcome: Text;
    begin
        Item.DeleteAll();
        Item.Code := 'S0';
        Item.Name := 's';
        Item.Insert();
        Commit();
        Log.Reset();
        Log.Setup(Doc, PortId, 1, false);
        ClearLastError();
        if Codeunit.Run(Codeunit::"LT XpW Runner") then
            Outcome := 'ok'
        else
            Outcome := 'error:' + GetLastErrorText() + '|' + GetLastErrorCode();
        exit(Outcome + ' ## rows=' + Format(Item.Count()) + ' ## table OnInsert=' + Format(Log.Count('T.OnInsert')) + ' ## subscriber=' + Format(Log.Count('Sub.AfterInsert')) + ' ## AfterInsertRecord=' + Format(Log.Count('AfterInsert')) + ' ## last=' + Log.Last());
    end;

    procedure Import(PortId: Integer; Doc: Text): Text
    begin
        exit(ImportRun(PortId, 1, Doc, false));
    end;

    // The same import called directly inside asserterror (the form of XpPrefixedImport.al); the rows are read after the error.
    procedure ImportAsserterror(PortId: Integer; Doc: Text): Text
    var
        Item: Record "LT XpW Item";
        Log: Codeunit "LT XpW Log";
        TB: Codeunit "Temp Blob";
        OS: OutStream;
        InS: InStream;
    begin
        Item.DeleteAll();
        Item.Code := 'S0';
        Item.Name := 's';
        Item.Insert();
        Commit();
        Log.Reset();
        TB.CreateOutStream(OS, TextEncoding::UTF8);
        OS.WriteText(Doc);
        TB.CreateInStream(InS);
        ClearLastError();
        asserterror Xmlport.Import(PortId, InS);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode() + ' ## rows=' + DumpRows() + ' ## trace=' + Log.Dump());
    end;

    procedure ExportText(PortId: Integer): Text
    begin
        exit(ExportTextEnc(PortId, TextEncoding::UTF16));
    end;

    procedure ExportTextEnc(PortId: Integer; Enc: TextEncoding): Text
    var
        Item: Record "LT XpW Item";
        TB: Codeunit "Temp Blob";
        Log: Codeunit "LT XpW Log";
        OS: OutStream;
        InS: InStream;
        Line: Text;
        Result: Text;
    begin
        Item.DeleteAll();
        Item.Code := 'E1';
        Item.Name := 'en';
        Item.Qty := 3;
        Item.Amount := 2.5;
        Item.Active := true;
        Item.Due := DMY2Date(31, 1, 2026);
        Item.Note := 'nn';
        Item.Insert();
        Commit();
        Log.Reset();
        TB.CreateOutStream(OS);
        ClearLastError();
        asserterror begin
            Xmlport.Export(PortId, OS);
            TB.CreateInStream(InS, Enc);
            while not InS.EOS() do begin
                InS.ReadText(Line);
                Result += Line;
            end;
            Error('exported');
        end;
        if GetLastErrorText() = 'exported' then
            exit(Result);
        exit('error:' + GetLastErrorText() + '|' + GetLastErrorCode());
    end;

    procedure Reimport(PortId: Integer; Exported: Text): Text
    begin
        exit(ImportRun(PortId, 1, Exported, true));
    end;

    // --- document builders: an empty prefix means no prefix and no colon ---

    procedure Tag(Pfx: Text; Name: Text): Text
    begin
        if Pfx = '' then
            exit(Name);
        exit(Pfx + ':' + Name);
    end;

    procedure El(Pfx: Text; Name: Text; Val: Text): Text
    begin
        exit('<' + Tag(Pfx, Name) + '>' + Val + '</' + Tag(Pfx, Name) + '>');
    end;

    procedure DeclP(): Text
    begin
        exit(' xmlns:p=''urn:xp''');
    end;

    procedure DeclPQ(): Text
    begin
        exit(' xmlns:p=''urn:xp'' xmlns:q=''urn:xq''');
    end;

    procedure DeclPQSame(): Text
    begin
        exit(' xmlns:p=''urn:xp'' xmlns:q=''urn:xp''');
    end;

    procedure Root(Pfx: Text; Decl: Text; Inner: Text): Text
    begin
        exit('<' + Tag(Pfx, 'Items') + Decl + '>' + Inner + '</' + Tag(Pfx, 'Items') + '>');
    end;

    // An item with Code, Name and Qty; one prefix for the item and one for each field element.
    procedure Item3(Ip: Text; Cp: Text; Np: Text; Qp: Text; Code: Text; Name: Text; Qty: Text): Text
    begin
        exit('<' + Tag(Ip, 'Item') + '>' + El(Cp, 'Code', Code) + El(Np, 'Name', Name) + El(Qp, 'Qty', Qty) + '</' + Tag(Ip, 'Item') + '>');
    end;

    procedure ItemP(Code: Text; Name: Text; Qty: Text): Text
    begin
        exit(Item3('p', 'p', 'p', 'p', Code, Name, Qty));
    end;

    // A good document with N items R1..RN, all elements prefixed p.
    procedure Good(N: Integer): Text
    var
        I: Integer;
        Inner: Text;
    begin
        for I := 1 to N do
            Inner += ItemP('R' + Format(I), 'n' + Format(I), Format(I));
        exit(Root('p', DeclP(), Inner));
    end;

    // N good items followed by the item Bad.
    procedure GoodThen(N: Integer; Bad: Text): Text
    var
        I: Integer;
        Inner: Text;
    begin
        for I := 1 to N do
            Inner += ItemP('R' + Format(I), 'n' + Format(I), Format(I));
        exit(Root('p', DeclP(), Inner + Bad));
    end;
}

codeunit 74153 "LT XpW Import"
{
    Subtype = Test;
    TestPermissions = Disabled;

    [Test]
    procedure One_Field_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc p', H.Import(74154, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + '</p:Item>')));
        Observer.Observe('doc p two rows', H.Import(74154, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + '</p:Item><p:Item>' + H.El('p', 'Code', 'A2') + '</p:Item>')));
        Observer.Observe('doc x same uri', H.Import(74154, '<x:Items xmlns:x=''urn:xp''><x:Item><x:Code>A1</x:Code></x:Item></x:Items>'));
        Observer.Observe('doc default ns', H.Import(74154, '<Items xmlns=''urn:xp''><Item><Code>A1</Code></Item></Items>'));
        Observer.Observe('doc no ns', H.Import(74154, '<Items><Item><Code>A1</Code></Item></Items>'));
        Exported := H.ExportText(74154);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74154, Exported));
        Observer.Expect('doc p', 'ok ## rows=A1=:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc p two rows', 'ok ## rows=A1=:0:0:false::;A2=:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,T.OnInsert A2,Sub.AfterInsert A2,');
        Observer.Expect('doc x same uri', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc default ns', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc no ns', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Verify();
    end;

    [Test]
    procedure Three_Fields_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc p', H.Import(74155, H.Good(1)));
        Observer.Observe('doc p three rows', H.Import(74155, H.Good(3)));
        Observer.Observe('doc x same uri', H.Import(74155, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Observer.Observe('doc default ns', H.Import(74155, '<Items xmlns=''urn:xp''>' + H.Item3('', '', '', '', 'A1', 'a', '1') + '</Items>'));
        Observer.Observe('doc no ns', H.Import(74155, H.Root('', '', H.Item3('', '', '', '', 'A1', 'a', '1'))));
        Observer.Observe('doc p declared unused', H.Import(74155, H.Root('', H.DeclP(), H.Item3('', '', '', '', 'A1', 'a', '1'))));
        Observer.Observe('doc root only p', H.Import(74155, H.Root('p', H.DeclP(), H.Item3('', '', '', '', 'A1', 'a', '1'))));
        Observer.Observe('doc fields only p', H.Import(74155, H.Root('', H.DeclP(), H.Item3('', 'p', 'p', 'p', 'A1', 'a', '1'))));
        Observer.Observe('doc item and fields p, root plain', H.Import(74155, H.Root('', H.DeclP(), H.ItemP('A1', 'a', '1'))));
        Exported := H.ExportText(74155);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74155, Exported));
        Observer.Expect('doc p', 'ok ## rows=R1=n1:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,');
        Observer.Expect('doc p three rows', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;R3=n3:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,T.OnInsert R3,Sub.AfterInsert R3,');
        Observer.Expect('doc x same uri', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc default ns', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc no ns', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc p declared unused', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc root only p', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc fields only p', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc item and fields p, root plain', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Verify();
    end;







    [Test]
    procedure Many_Fields_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
        Item: Text;
    begin
        Item := '<p:Item>' + H.El('p', 'Code', 'M1') + H.El('p', 'Name', 'mm') + H.El('p', 'Qty', '7') + H.El('p', 'Amount', '2.5') + H.El('p', 'Active', 'true') + H.El('p', 'Due', '2026-01-31') + H.El('p', 'Note', 'nn') + '</p:Item>';
        Observer.Observe('doc p seven fields', H.Import(74156, H.Root('p', H.DeclP(), Item)));
        Observer.Observe('doc p two rows', H.Import(74156, H.Root('p', H.DeclP(), Item + Item.Replace('M1', 'M2'))));
        Observer.Observe('doc x same uri', H.Import(74156, '<x:Items xmlns:x=''urn:xp''>' + Item.Replace('p:', 'x:') + '</x:Items>'));
        Observer.Observe('doc last field plain', H.Import(74156, H.Root('p', H.DeclP(), Item.Replace('<p:Note>nn</p:Note>', '<Note>nn</Note>'))));
        Observer.Observe('doc bad date', H.Import(74156, H.Root('p', H.DeclP(), Item.Replace('2026-01-31', 'xx'))));
        Exported := H.ExportText(74156);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74156, Exported));
        Observer.Expect('doc p seven fields', 'ok ## rows=M1=mm:7:2.5:true:2026-01-31:nn;S0=s:0:0:false::; ## trace=T.OnInsert M1,Sub.AfterInsert M1,');
        Observer.Expect('doc p two rows', 'ok ## rows=M1=mm:7:2.5:true:2026-01-31:nn;M2=mm:7:2.5:true:2026-01-31:nn;S0=s:0:0:false::; ## trace=T.OnInsert M1,Sub.AfterInsert M1,T.OnInsert M2,Sub.AfterInsert M2,');
        Observer.Expect('doc x same uri', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc last field plain', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Note''. List of possible elements expected: ''Note'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc bad date', 'error:The format of the Date ''xx'' does not match your device''s date settings.\\Make sure that the day, month, and year are in the correct order and use the correct separator (such as - or /). Alternatively, you can always use the format ''yyyy-mm-dd''.|Evaluate ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>    <p:Amount>2.50</p:Amount>    <p:Active>true</p:Active>    <p:Due>2026-01-31</p:Due>    <p:Note>nn</p:Note>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:2.5:true:2026-01-31:nn;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Verify();
    end;

    [Test]
    procedure Triggers_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc p one row', H.Import(74157, H.Good(1)));
        Observer.Observe('doc p three rows', H.Import(74157, H.Good(3)));
        Observer.Observe('doc x same uri', H.Import(74157, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Exported := H.ExportText(74157);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74157, Exported));
        Observer.Expect('doc p one row', 'ok ## rows=R1=n1:1:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,PostXmlPort,');
        Observer.Expect('doc p three rows', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;R3=n3:3:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,AfterInit,Assign Code=R3,Assign Name=n3,Assign Qty=3,BeforeInsert R3,T.OnInsert R3,Sub.AfterInsert R3,AfterInsert R3,PostXmlPort,');
        Observer.Expect('doc x same uri', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=E1,Assign Name=en,Assign Qty=3,BeforeInsert E1,T.OnInsert E1,Sub.AfterInsert E1,AfterInsert E1,PostXmlPort,');
        Observer.Verify();
    end;

    [Test]
    procedure UseLax_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc p', H.Import(74158, H.Good(2)));
        Observer.Observe('doc p extra child', H.Import(74158, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Extra', 'e') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('doc p unknown last child', H.Import(74158, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + H.El('p', 'Extra', 'e') + '</p:Item>')));
        Observer.Observe('doc p unprefixed unknown child', H.Import(74158, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('', 'Extra', 'e') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('doc x same uri', H.Import(74158, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Observer.Observe('doc default ns', H.Import(74158, '<Items xmlns=''urn:xp''>' + H.Item3('', '', '', '', 'A1', 'a', '1') + '</Items>'));
        Observer.Observe('doc no ns', H.Import(74158, H.Root('', '', H.Item3('', '', '', '', 'A1', 'a', '1'))));
        Observer.Observe('doc other root name', H.Import(74158, '<p:Other xmlns:p=''urn:xp''>' + H.ItemP('A1', 'a', '1') + '</p:Other>'));
        Observer.Observe('doc wrong child', H.Import(74158, H.GoodThen(1, '<p:Foo/>')));
        Exported := H.ExportText(74158);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74158, Exported));
        Observer.Expect('doc p', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,');
        Observer.Expect('doc p extra child', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Extra'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp'' as well as any element in namespace ''##other''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc p unknown last child', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Extra'' in namespace ''urn:xp''. List of possible elements expected: any element in namespace ''##other''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc p unprefixed unknown child', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Extra''. List of possible elements expected: ''Name'' in namespace ''urn:xp'' as well as any element in namespace ''##other''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc x same uri', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc default ns', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc no ns', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc other root name', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Other'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc wrong child', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xp'' as well as any element in namespace ''##other''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Verify();
    end;







    [Test]
    procedure MinOccursZero_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc full', H.Import(74159, H.Good(1)));
        Observer.Observe('doc Name missing', H.Import(74159, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('doc Qty missing', H.Import(74159, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + '</p:Item>')));
        Observer.Observe('doc Name and Qty missing', H.Import(74159, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + '</p:Item>')));
        Observer.Observe('doc Code missing', H.Import(74159, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('doc empty root', H.Import(74159, H.Root('p', H.DeclP(), '')));
        Observer.Observe('doc self-closing root', H.Import(74159, '<p:Items xmlns:p=''urn:xp''/>'));
        Observer.Observe('doc Name missing, plain Name present', H.Import(74159, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('doc x same uri', H.Import(74159, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Exported := H.ExportText(74159);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74159, Exported));
        Observer.Expect('doc full', 'ok ## rows=R1=n1:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,');
        Observer.Expect('doc Name missing', 'ok ## rows=A1=:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc Qty missing', 'ok ## rows=A1=a:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc Name and Qty missing', 'ok ## rows=A1=:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc Code missing', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc empty root', 'ok ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc self-closing root', 'ok ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc Name missing, plain Name present', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name''. List of possible elements expected: ''Name, Qty'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc x same uri', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Verify();
    end;







    [Test]
    procedure XmlName_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc by xml name', H.Import(74160, H.Good(2)));
        Observer.Observe('doc by element name', H.Import(74160, '<p:Wrapper xmlns:p=''urn:xp''><p:Row><p:Id>A1</p:Id><p:Label>a</p:Label><p:Count>1</p:Count></p:Row></p:Wrapper>'));
        Observer.Observe('doc x same uri', H.Import(74160, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Exported := H.ExportText(74160);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74160, Exported));
        Observer.Expect('doc by xml name', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,');
        Observer.Expect('doc by element name', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Wrapper'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc x same uri', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoPrefixes_SameNamespace()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Exported := H.ExportText(74161);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74161, Exported));
        Observer.Observe('doc as the port (p root, q item, p Code, q Name, p Qty)', H.Import(74161, H.Root('p', H.DeclPQSame(), H.Item3('q', 'p', 'q', 'p', 'A1', 'a', '1'))));
        Observer.Observe('doc all p', H.Import(74161, H.Root('p', H.DeclP(), H.ItemP('A1', 'a', '1'))));
        Observer.Observe('doc all q', H.Import(74161, H.Root('q', ' xmlns:q=''urn:xp''', H.Item3('q', 'q', 'q', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc p and q swapped roles', H.Import(74161, H.Root('q', H.DeclPQSame(), H.Item3('p', 'q', 'p', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc as the port, q undeclared', H.Import(74161, H.Root('p', H.DeclP(), H.Item3('q', 'p', 'q', 'p', 'A1', 'a', '1'))));
        Observer.Observe('doc default ns', H.Import(74161, '<Items xmlns=''urn:xp''>' + H.Item3('', '', '', '', 'A1', 'a', '1') + '</Items>'));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp" xmlns:q="urn:xp">  <q:Item>    <p:Code>E1</p:Code>    <q:Name>en</q:Name>    <p:Qty>3</p:Qty>  </q:Item></p:Items>');
        Observer.Expect('reimport of export', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc as the port (p root, q item, p Code, q Name, p Qty)', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc all p', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc all q', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc p and q swapped roles', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc as the port, q undeclared', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc default ns', 'error:The ''urn:xp:Code'' element is not declared.|XmlPortImport:XmlSchema ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoPrefixes_LastFieldOtherNamespace()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Exported := H.ExportText(74162);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74162, Exported));
        Observer.Observe('doc as the port (p root, item, Code, Name; q Qty)', H.Import(74162, H.Root('p', H.DeclPQ(), H.Item3('p', 'p', 'p', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc all p', H.Import(74162, H.Root('p', H.DeclP(), H.ItemP('A1', 'a', '1'))));
        Observer.Observe('doc q bound to urn:xp', H.Import(74162, H.Root('p', ' xmlns:p=''urn:xp'' xmlns:q=''urn:xp''', H.Item3('p', 'p', 'p', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc namespaces swapped', H.Import(74162, H.Root('p', ' xmlns:p=''urn:xq'' xmlns:q=''urn:xp''', H.Item3('p', 'p', 'p', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc Qty plain', H.Import(74162, H.Root('p', H.DeclPQ(), H.Item3('p', 'p', 'p', '', 'A1', 'a', '1'))));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp" xmlns:q="urn:xq">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <q:Qty>3</q:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Expect('doc as the port (p root, item, Code, Name; q Qty)', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc all p', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc q bound to urn:xp', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc namespaces swapped', 'error:Imported XML cannot validate with the schema: The ''urn:xq:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc Qty plain', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty''. List of possible elements expected: ''Qty'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoPrefixes_ItemInOtherNamespace()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Exported := H.ExportText(74163);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74163, Exported));
        Observer.Observe('doc as the port (p root; q item and fields)', H.Import(74163, H.Root('p', H.DeclPQ(), H.Item3('q', 'q', 'q', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc all p', H.Import(74163, H.Root('p', H.DeclP(), H.ItemP('A1', 'a', '1'))));
        Observer.Observe('doc all q', H.Import(74163, H.Root('q', ' xmlns:q=''urn:xq''', H.Item3('q', 'q', 'q', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc namespaces swapped', H.Import(74163, H.Root('p', ' xmlns:p=''urn:xq'' xmlns:q=''urn:xp''', H.Item3('q', 'q', 'q', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc two rows as the port', H.Import(74163, H.Root('p', H.DeclPQ(), H.Item3('q', 'q', 'q', 'q', 'A1', 'a', '1') + H.Item3('q', 'q', 'q', 'q', 'A2', 'b', '2'))));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp" xmlns:q="urn:xq">  <q:Item>    <q:Code>E1</q:Code>    <q:Name>en</q:Name>    <q:Qty>3</q:Qty>  </q:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Expect('doc as the port (p root; q item and fields)', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc all p', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc all q', 'error:Imported XML cannot validate with the schema: The ''urn:xq:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc namespaces swapped', 'error:Imported XML cannot validate with the schema: The ''urn:xq:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc two rows as the port', 'ok ## rows=A1=a:1:0:false::;A2=b:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,T.OnInsert A2,Sub.AfterInsert A2,');
        Observer.Verify();
    end;

    [Test]
    procedure TwoPrefixes_RootInOtherNamespace()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Exported := H.ExportText(74164);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74164, Exported));
        Observer.Observe('doc as the port (q root; p rest)', H.Import(74164, H.Root('q', H.DeclPQ(), H.ItemP('A1', 'a', '1'))));
        Observer.Observe('doc all p', H.Import(74164, H.Root('p', H.DeclP(), H.ItemP('A1', 'a', '1'))));
        Observer.Observe('doc all q', H.Import(74164, H.Root('q', ' xmlns:q=''urn:xq''', H.Item3('q', 'q', 'q', 'q', 'A1', 'a', '1'))));
        Observer.Observe('doc namespaces swapped', H.Import(74164, H.Root('q', ' xmlns:p=''urn:xq'' xmlns:q=''urn:xp''', H.ItemP('A1', 'a', '1'))));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><q:Items xmlns:p="urn:xp" xmlns:q="urn:xq">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></q:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Expect('doc as the port (q root; p rest)', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc all p', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc all q', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xq'' has invalid child element ''Item'' in namespace ''urn:xq''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc namespaces swapped', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure TwoPrefixes_FirstFieldOtherNamespace()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Exported := H.ExportText(74165);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74165, Exported));
        Observer.Observe('doc as the port (q Code; p rest)', H.Import(74165, H.Root('p', H.DeclPQ(), H.Item3('p', 'q', 'p', 'p', 'A1', 'a', '1'))));
        Observer.Observe('doc all p', H.Import(74165, H.Root('p', H.DeclP(), H.ItemP('A1', 'a', '1'))));
        Observer.Observe('doc namespaces swapped', H.Import(74165, H.Root('p', ' xmlns:p=''urn:xq'' xmlns:q=''urn:xp''', H.Item3('p', 'q', 'p', 'p', 'A1', 'a', '1'))));
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp" xmlns:q="urn:xq">  <p:Item>    <q:Code>E1</q:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Expect('doc as the port (q Code; p rest)', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert A1,Sub.AfterInsert A1,');
        Observer.Expect('doc all p', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Code'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xq''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('doc namespaces swapped', 'error:Imported XML cannot validate with the schema: The ''urn:xq:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Verify();
    end;

    [Test]
    procedure Document_Structure_Errors()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
    begin
        Observer.Observe('good document', H.Import(74157, H.Good(2)));
        Observer.Observe('other root name, prefixed p', H.Import(74157, '<p:Other xmlns:p=''urn:xp''>' + H.ItemP('A1', 'a', '1') + '</p:Other>'));
        Observer.Observe('other root name, plain', H.Import(74157, '<Other xmlns=''urn:xp''>' + H.Item3('', '', '', '', 'A1', 'a', '1') + '</Other>'));
        Observer.Observe('undeclared prefix p', H.Import(74157, '<p:Items>' + H.ItemP('A1', 'a', '1') + '</p:Items>'));
        Observer.Observe('undeclared prefix q on a child', H.Import(74157, H.Root('p', H.DeclP(), '<q:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</q:Item>')));
        Observer.Observe('p bound to another namespace', H.Import(74157, '<p:Items xmlns:p=''urn:other''>' + H.ItemP('A1', 'a', '1') + '</p:Items>'));
        Observer.Observe('child prefix bound to another namespace', H.Import(74157, H.Root('p', H.DeclP() + ' xmlns:o=''urn:other''', '<o:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</o:Item>')));
        Observer.Observe('default namespace on the root, p children', H.Import(74157, '<Items xmlns=''urn:xp'' xmlns:p=''urn:xp''>' + H.ItemP('A1', 'a', '1') + '</Items>'));
        Observer.Observe('default namespace on the item', H.Import(74157, H.Root('p', H.DeclP(), '<Item xmlns=''urn:xp''>' + H.El('', 'Code', 'A1') + H.El('', 'Name', 'a') + H.El('', 'Qty', '1') + '</Item>')));
        Observer.Observe('default namespace on the item, p fields', H.Import(74157, H.Root('p', H.DeclP(), '<Item xmlns=''urn:xp''>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</Item>')));
        Observer.Observe('empty default namespace on the item', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item xmlns=''''>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('default namespace on a field', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + '<Name xmlns=''urn:xp''>a</Name>' + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('xml declaration and comment before the root', H.Import(74157, '<?xml version="1.0"?><!-- c -->' + H.Good(1)));
        Observer.Observe('whitespace between the elements', H.Import(74157, '<p:Items xmlns:p=''urn:xp''> <p:Item> <p:Code>A1</p:Code> <p:Name>a</p:Name> <p:Qty>1</p:Qty> </p:Item> </p:Items>'));
        Observer.Expect('good document', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,PostXmlPort,');
        Observer.Expect('other root name, prefixed p', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Other'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('other root name, plain', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Other'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('undeclared prefix p', 'error:''p'' is an undeclared prefix. Line 1, position 2.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('undeclared prefix q on a child', 'error:''q'' is an undeclared prefix. Line 1, position 28.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('p bound to another namespace', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('child prefix bound to another namespace', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:other''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('default namespace on the root, p children', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('default namespace on the item', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('default namespace on the item, p fields', 'error:The Element <Item> is expected by Min Occurs value: Once. Element received: <Item>.|XmlPortMetadata ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('empty default namespace on the item', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,BeforeInsert A1,T.OnInsert A1,Sub.AfterInsert A1,AfterInsert A1,PostXmlPort,');
        Observer.Expect('default namespace on a field', 'error:The Element <Name> is expected by Min Occurs value: Once. Element received: <Name>.|XmlPortMetadata ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,');
        Observer.Expect('xml declaration and comment before the root', 'ok ## rows=R1=n1:1:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,PostXmlPort,');
        Observer.Expect('whitespace between the elements', 'ok ## rows=A1=a:1:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,BeforeInsert A1,T.OnInsert A1,Sub.AfterInsert A1,AfterInsert A1,PostXmlPort,');
        Observer.Verify();
    end;







    [Test]
    procedure Document_WrongChild_And_Incomplete()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
    begin
        Observer.Observe('prefixed wrong child first', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Foo', 'x') + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('prefixed wrong child between', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Foo', 'x') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('prefixed wrong child last', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + H.El('p', 'Foo', 'x') + '</p:Item>')));
        Observer.Observe('plain wrong child last', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + H.El('', 'Foo', 'x') + '</p:Item>')));
        Observer.Observe('wrong child in the root', H.Import(74157, H.Root('p', H.DeclP(), H.El('p', 'Foo', 'x'))));
        Observer.Observe('wrong child in the root after a good item', H.Import(74157, H.Root('p', H.DeclP(), H.ItemP('A1', 'a', '1') + H.El('p', 'Foo', 'x'))));
        Observer.Observe('fields in the wrong order', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Name', 'a') + H.El('p', 'Code', 'A1') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('Name missing', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Observe('Qty missing', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + H.El('p', 'Name', 'a') + '</p:Item>')));
        Observer.Observe('Code only', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'A1') + '</p:Item>')));
        Observer.Observe('empty item', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item/>')));
        Observer.Observe('empty root', H.Import(74157, H.Root('p', H.DeclP(), '')));
        Observer.Observe('self-closing root', H.Import(74157, '<p:Items xmlns:p=''urn:xp''/>'));
        Observer.Observe('text in the root', H.Import(74157, H.Root('p', H.DeclP(), 'text')));
        Observer.Observe('truncated in the second item', H.Import(74157, '<p:Items xmlns:p=''urn:xp''>' + H.ItemP('A1', 'a', '1') + '<p:Item><p:Code>A2</p:Code><p:Na'));
        Observer.Observe('truncated before the root end tag', H.Import(74157, '<p:Items xmlns:p=''urn:xp''>' + H.ItemP('A1', 'a', '1')));
        Observer.Observe('mismatched end tag', H.Import(74157, '<p:Items xmlns:p=''urn:xp''>' + H.ItemP('A1', 'a', '1') + '</q:Items>'));
        Observer.Observe('empty document', H.Import(74157, ''));
        Observer.Expect('prefixed wrong child first', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,');
        Observer.Expect('prefixed wrong child between', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,');
        Observer.Expect('prefixed wrong child last', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,');
        Observer.Expect('plain wrong child last', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,');
        Observer.Expect('wrong child in the root', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('wrong child in the root after a good item', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,BeforeInsert A1,T.OnInsert A1,Sub.AfterInsert A1,AfterInsert A1,');
        Observer.Expect('fields in the wrong order', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,');
        Observer.Expect('Name missing', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,');
        Observer.Expect('Qty missing', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Qty'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,');
        Observer.Expect('Code only', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,');
        Observer.Expect('empty item', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('empty root', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('self-closing root', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('text in the root', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('truncated in the second item', 'error:Unexpected end of file while parsing Name has occurred. Line 1, position 129.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,BeforeInsert A1,T.OnInsert A1,Sub.AfterInsert A1,AfterInsert A1,AfterInit,Assign Code=A2,');
        Observer.Expect('truncated before the root end tag', 'error:Unexpected end of file has occurred. The following elements are not closed: p:Items. Line 1, position 97.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,BeforeInsert A1,T.OnInsert A1,Sub.AfterInsert A1,AfterInsert A1,');
        Observer.Expect('mismatched end tag', 'error:The ''p:Items'' start tag on line 1 position 2 does not match the end tag of ''q:Items''. Line 1, position 99.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=A1,Assign Name=a,Assign Qty=1,BeforeInsert A1,T.OnInsert A1,Sub.AfterInsert A1,AfterInsert A1,');
        Observer.Expect('empty document', 'error:Cannot import the specified XML document because the file is empty.|XmlPortData ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Verify();
    end;







    [Test]
    procedure Error_After_GoodRecords()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Foo: Text;
        BadQty: Text;
        Dup: Text;
    begin
        Foo := '<p:Item>' + H.El('p', 'Code', 'X1') + H.El('p', 'Foo', 'x') + '</p:Item>';
        BadQty := H.Item3('p', 'p', 'p', 'p', 'X1', 'x', 'abc');
        Dup := H.ItemP('R1', 'dup', '9');
        Observer.Observe('good 12 rows', H.ImportSummary(74157, H.Good(12)));
        Observer.Observe('wrong child after 0 good', H.Import(74157, H.GoodThen(0, Foo)));
        Observer.Observe('wrong child after 1 good', H.Import(74157, H.GoodThen(1, Foo)));
        Observer.Observe('wrong child after 2 good', H.Import(74157, H.GoodThen(2, Foo)));
        Observer.Observe('wrong child after 12 good', H.ImportSummary(74157, H.GoodThen(12, Foo)));
        Observer.Observe('Qty abc after 0 good', H.Import(74157, H.GoodThen(0, BadQty)));
        Observer.Observe('Qty abc after 1 good', H.Import(74157, H.GoodThen(1, BadQty)));
        Observer.Observe('Qty abc after 12 good', H.ImportSummary(74157, H.GoodThen(12, BadQty)));
        Observer.Observe('duplicate key after 1 good', H.Import(74157, H.GoodThen(1, Dup)));
        Observer.Observe('duplicate key after 12 good', H.ImportSummary(74157, H.GoodThen(12, Dup)));
        Observer.Observe('truncated after 2 good', H.Import(74157, '<p:Items xmlns:p=''urn:xp''>' + H.ItemP('R1', 'n1', '1') + H.ItemP('R2', 'n2', '2') + '<p:Item><p:Code>R3</p:Code>'));
        Observer.Observe('undeclared prefix item after 2 good', H.Import(74157, H.GoodThen(2, '<q:Item>' + H.El('p', 'Code', 'X1') + H.El('p', 'Name', 'a') + H.El('p', 'Qty', '1') + '</q:Item>')));
        Observer.Observe('plain item after 2 good', H.Import(74157, H.GoodThen(2, H.Item3('', '', '', '', 'X1', 'a', '1'))));
        Observer.Observe('Name missing after 2 good', H.Import(74157, H.GoodThen(2, '<p:Item>' + H.El('p', 'Code', 'X1') + H.El('p', 'Qty', '1') + '</p:Item>')));
        Observer.Expect('good 12 rows', 'ok ## rows=13 ## table OnInsert=12 ## subscriber=12 ## AfterInsertRecord=12 ## last=PostXmlPort');
        Observer.Expect('wrong child after 0 good', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=X1,');
        Observer.Expect('wrong child after 1 good', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=X1,');
        Observer.Expect('wrong child after 2 good', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,AfterInit,Assign Code=X1,');
        Observer.Expect('wrong child after 12 good', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=1 ## table OnInsert=12 ## subscriber=12 ## AfterInsertRecord=12 ## last=Assign Code=X1');
        Observer.Expect('Qty abc after 0 good', 'error:The value "abc" can''t be evaluated into type Integer.|Evaluate ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=X1,Assign Name=x,');
        Observer.Expect('Qty abc after 1 good', 'error:The value "abc" can''t be evaluated into type Integer.|Evaluate ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=X1,Assign Name=x,');
        Observer.Expect('Qty abc after 12 good', 'error:The value "abc" can''t be evaluated into type Integer.|Evaluate ## rows=1 ## table OnInsert=12 ## subscriber=12 ## AfterInsertRecord=12 ## last=Assign Name=x');
        Observer.Expect('duplicate key after 1 good', 'error:The record in table LT XpW Item already exists. Identification fields and values: Code=''R1''|DB:RecordExists ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R1,Assign Name=dup,Assign Qty=9,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,PostXmlPort,');
        Observer.Expect('duplicate key after 12 good', 'error:The record in table LT XpW Item already exists. Identification fields and values: Code=''R1''|DB:RecordExists ## rows=1 ## table OnInsert=13 ## subscriber=13 ## AfterInsertRecord=13 ## last=PostXmlPort');
        Observer.Expect('truncated after 2 good', 'error:Unexpected end of file has occurred. The following elements are not closed: p:Item, p:Items. Line 1, position 196.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,AfterInit,Assign Code=R3,');
        Observer.Expect('undeclared prefix item after 2 good', 'error:''q'' is an undeclared prefix. Line 1, position 170.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,');
        Observer.Expect('plain item after 2 good', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,');
        Observer.Expect('Name missing after 2 good', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,AfterInit,Assign Code=X1,');
        Observer.Verify();
    end;







    [Test]
    procedure Error_Forms_Asserterror_And_Variable()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Foo: Text;
    begin
        Foo := '<p:Item>' + H.El('p', 'Code', 'X1') + H.El('p', 'Foo', 'x') + '</p:Item>';
        Observer.Observe('asserterror, good 2 rows then wrong child', H.ImportAsserterror(74157, H.GoodThen(2, Foo)));
        Observer.Observe('asserterror, truncated', H.ImportAsserterror(74157, '<p:Items xmlns:p=''urn:xp''>' + H.ItemP('R1', 'n1', '1') + '<p:Item><p:Code>R3</p:Code>'));
        Observer.Observe('asserterror, undeclared prefix', H.ImportAsserterror(74157, '<p:Items>' + H.ItemP('A1', 'a', '1') + '</p:Items>'));
        Observer.Observe('variable form, good 2 rows', H.ImportRun(74157, 2, H.Good(2), false));
        Observer.Observe('variable form, good 2 rows then wrong child', H.ImportRun(74157, 2, H.GoodThen(2, Foo), false));
        Observer.Observe('variable form, x prefix', H.ImportRun(74157, 2, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>', false));
        Observer.Observe('variable form, undeclared prefix', H.ImportRun(74157, 2, '<p:Items>' + H.ItemP('A1', 'a', '1') + '</p:Items>', false));
        Observer.Observe('variable form on the port without triggers, good', H.ImportRun(74155, 3, H.Good(2), false));
        Observer.Observe('variable form on the port without triggers, error', H.ImportRun(74155, 3, H.GoodThen(1, Foo), false));
        Observer.Observe('UTF-16 document, good', H.ImportRun(74157, 1, H.Good(2), true));
        Observer.Expect('asserterror, good 2 rows then wrong child', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,AfterInit,Assign Code=X1,');
        Observer.Expect('asserterror, truncated', 'error:Unexpected end of file has occurred. The following elements are not closed: p:Item, p:Items. Line 1, position 125.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R3,');
        Observer.Expect('asserterror, undeclared prefix', 'error:''p'' is an undeclared prefix. Line 1, position 2.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('variable form, good 2 rows', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,PostXmlPort,');
        Observer.Expect('variable form, good 2 rows then wrong child', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,AfterInit,Assign Code=X1,');
        Observer.Expect('variable form, x prefix', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('variable form, undeclared prefix', 'error:''p'' is an undeclared prefix. Line 1, position 2.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('variable form on the port without triggers, good', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,');
        Observer.Expect('variable form on the port without triggers, error', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Foo'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,');
        Observer.Expect('UTF-16 document, good', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=R2,Assign Name=n2,Assign Qty=2,BeforeInsert R2,T.OnInsert R2,Sub.AfterInsert R2,AfterInsert R2,PostXmlPort,');
        Observer.Verify();
    end;







    [Test]
    procedure RowErrors_AfterGoodRow_SubscriberCount()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Ok: Text;
    begin
        Ok := H.ItemP('R1', 'n1', '1');
        Observer.Observe('good row then p:Bad child of the root', H.Import(74157, H.Root('p', H.DeclP(), Ok + '<p:Bad/>')));
        Observer.Observe('good row then incomplete row (Code only)', H.Import(74157, H.Root('p', H.DeclP(), Ok + '<p:Item>' + H.El('p', 'Code', 'Q2') + '</p:Item>')));
        Observer.Observe('good row then item with default namespace urn:z', H.Import(74157, H.Root('p', H.DeclP(), Ok + '<Item xmlns=''urn:z''/>')));
        Observer.Observe('good row then item with default namespace urn:xp and plain children', H.Import(74157, H.Root('p', H.DeclP(), Ok + '<Item xmlns=''urn:xp''>' + H.El('', 'Code', 'Q2') + H.El('', 'Name', 'b') + H.El('', 'Qty', '2') + '</Item>')));
        Observer.Observe('good row then unprefixed row', H.Import(74157, H.Root('p', H.DeclP(), Ok + H.Item3('', '', '', '', 'Q2', 'b', '2'))));
        Observer.Observe('good row then row with p bound to urn:other', H.Import(74157, H.Root('p', H.DeclP(), Ok + '<p:Item xmlns:p=''urn:other''>' + H.El('p', 'Code', 'Q2') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('good row then row with p bound to urn:xp again', H.Import(74157, H.Root('p', H.DeclP(), Ok + '<p:Item xmlns:p=''urn:xp''>' + H.El('p', 'Code', 'Q2') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('only row with p bound to urn:other', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item xmlns:p=''urn:other''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('only row with p bound to urn:xp again', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item xmlns:p=''urn:xp''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('only row with another prefix bound on the row', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item xmlns:o=''urn:xp''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('unknown attribute on a row', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item foo=''x''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('unknown attribute on the root', H.Import(74157, '<p:Items xmlns:p=''urn:xp'' foo=''x''>' + Ok + '</p:Items>'));
        Observer.Observe('unknown attribute on a field element', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + '<p:Code foo=''x''>Q1</p:Code>' + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('prefixed attribute on a row', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item p:foo=''x''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('overlong Code (26 characters)', H.Import(74157, H.Root('p', H.DeclP(), H.ItemP('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'b', '2'))));
        Observer.Observe('overlong Name (51 characters)', H.Import(74157, H.Root('p', H.DeclP(), H.ItemP('Q1', 'ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXY', '2'))));
        Observer.Observe('good row then overlong Code', H.Import(74157, H.Root('p', H.DeclP(), Ok + H.ItemP('ABCDEFGHIJKLMNOPQRSTUVWXYZ', 'b', '2'))));
        Observer.Observe('Qty 2147483648 (over Integer)', H.Import(74157, H.Root('p', H.DeclP(), H.ItemP('Q1', 'b', '2147483648'))));
        Observer.Observe('element child inside a field element', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item><p:Code><p:Foo/></p:Code>' + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('CDATA in a field element', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item><p:Code><![CDATA[Q1]]></p:Code>' + H.El('p', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('plain Name as second child of an all-prefixed row', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'Q1') + H.El('', 'Name', 'b') + H.El('p', 'Qty', '2') + '</p:Item>')));
        Observer.Observe('plain Qty as third child of an all-prefixed row', H.Import(74157, H.Root('p', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'b') + H.El('', 'Qty', '2') + '</p:Item>')));
        Observer.Expect('good row then p:Bad child of the root', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,');
        Observer.Expect('good row then incomplete row (Code only)', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has incomplete content. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=Q2,');
        Observer.Expect('good row then item with default namespace urn:z', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:z''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,');
        Observer.Expect('good row then item with default namespace urn:xp and plain children', 'error:The Element <Item> is unexpected.|XmlPortUnexpectedElement ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,');
        Observer.Expect('good row then unprefixed row', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,');
        Observer.Expect('good row then row with p bound to urn:other', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:other''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,');
        Observer.Expect('good row then row with p bound to urn:xp again', 'ok ## rows=Q2=b:2:0:false::;R1=n1:1:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,Assign Code=Q2,Assign Name=b,Assign Qty=2,BeforeInsert Q2,T.OnInsert Q2,Sub.AfterInsert Q2,AfterInsert Q2,PostXmlPort,');
        Observer.Expect('only row with p bound to urn:other', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:other''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('only row with p bound to urn:xp again', 'ok ## rows=Q1=b:2:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,Assign Name=b,Assign Qty=2,BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,PostXmlPort,');
        Observer.Expect('only row with another prefix bound on the row', 'ok ## rows=Q1=b:2:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,Assign Name=b,Assign Qty=2,BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,PostXmlPort,');
        Observer.Expect('unknown attribute on a row', 'error:Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('unknown attribute on the root', 'error:Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('unknown attribute on a field element', 'error:Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,');
        Observer.Expect('prefixed attribute on a row', 'error:Imported XML cannot validate with the schema: The ''urn:xp:foo'' attribute is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,');
        Observer.Expect('overlong Code (26 characters)', 'error:The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ|StringLengthExceeded ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,');
        Observer.Expect('overlong Name (51 characters)', 'error:The length of the string is 51, but it must be less than or equal to 50 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZABCDEFGHIJKLMNOPQRSTUVWXY|StringLengthExceeded ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,');
        Observer.Expect('good row then overlong Code', 'error:The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ|StringLengthExceeded ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=R1,Assign Name=n1,Assign Qty=1,BeforeInsert R1,T.OnInsert R1,Sub.AfterInsert R1,AfterInsert R1,AfterInit,');
        Observer.Expect('Qty 2147483648 (over Integer)', 'error:The value "2147483648" can''t be evaluated into type Integer.|Evaluate ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,Assign Name=b,');
        Observer.Expect('element child inside a field element', 'error:Imported XML cannot validate with the schema: The element ''urn:xp:Code'' cannot contain child element ''urn:xp:Foo'' because the parent element''s content model is text only.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,');
        Observer.Expect('CDATA in a field element', 'ok ## rows=Q1=b:2:0:false::;S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,Assign Name=b,Assign Qty=2,BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,PostXmlPort,');
        Observer.Expect('plain Name as second child of an all-prefixed row', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,');
        Observer.Expect('plain Qty as third child of an all-prefixed row', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Qty''. List of possible elements expected: ''Qty'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=PreXmlPort,AfterInit,Assign Code=Q1,Assign Name=b,');
        Observer.Verify();
    end;







    [Test]
    procedure FieldsOnly_ChildNaming_Positions()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('doc fields only, good', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('p:Bad under the root', H.Import(74166, H.Root('', H.DeclP(), '<p:Bad/>')));
        Observer.Observe('p:Bad under a row, first', H.Import(74166, H.Root('', H.DeclP(), '<Item><p:Bad/>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('p:Bad under a row, after Code', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + '<p:Bad/></Item>')));
        Observer.Observe('p:Bad under a row, after Name', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '<p:Bad/></Item>')));
        Observer.Observe('Bad under a row, plain', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + '<Bad/></Item>')));
        Observer.Observe('plain Name as second child', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('', 'Name', 'n') + '</Item>')));
        Observer.Observe('plain Code as first child', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('Name before Code', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Name', 'n') + H.El('p', 'Code', 'Q1') + '</Item>')));
        Observer.Observe('Code only', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + '</Item>')));
        Observer.Observe('good row then p:Bad row', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item><p:Bad/>')));
        Observer.Observe('good row then row with p:Bad', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item><Item>' + H.El('p', 'Code', 'Q2') + '<p:Bad/></Item>')));
        Observer.Observe('good row then prefixed row p:Item', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item><p:Item>' + H.El('p', 'Code', 'Q2') + H.El('p', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('p:Item row (first)', H.Import(74166, H.Root('', H.DeclP(), '<p:Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('p:Items root', H.Import(74166, H.Root('p', H.DeclP(), '<Item>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('p bound to urn:other on the row', H.Import(74166, H.Root('', H.DeclP(), '<Item xmlns:p=''urn:other''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('p bound to urn:xp again on the row', H.Import(74166, H.Root('', H.DeclP(), '<Item xmlns:p=''urn:xp''>' + H.El('p', 'Code', 'Q1') + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('overlong Code', H.Import(74166, H.Root('', H.DeclP(), '<Item>' + H.El('p', 'Code', 'ABCDEFGHIJKLMNOPQRSTUVWXYZ') + H.El('p', 'Name', 'n') + '</Item>')));
        Exported := H.ExportText(74166);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74166, Exported));
        Observer.Expect('doc fields only, good', 'ok ## rows=Q1=n:0:0:false::;S0=s:0:0:false::; ## trace=BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('p:Bad under the root', 'error:Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Item''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p:Bad under a row, first', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p:Bad under a row, after Code', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p:Bad under a row, after Name', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Bad'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('Bad under a row, plain', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Bad''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('plain Name as second child', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Name''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('plain Code as first child', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('Name before Code', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Name'' in namespace ''urn:xp''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('Code only', 'error:Imported XML cannot validate with the schema: The element ''Item'' has incomplete content. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('good row then p:Bad row', 'error:Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Item''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('good row then row with p:Bad', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('good row then prefixed row p:Item', 'error:Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('p:Item row (first)', 'error:Imported XML cannot validate with the schema: The element ''Items'' has invalid child element ''Item'' in namespace ''urn:xp''. List of possible elements expected: ''Item''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p:Items root', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Items'' element is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p bound to urn:other on the row', 'error:Imported XML cannot validate with the schema: The element ''Item'' has invalid child element ''Code'' in namespace ''urn:other''. List of possible elements expected: ''Code'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p bound to urn:xp again on the row', 'ok ## rows=Q1=n:0:0:false::;S0=s:0:0:false::; ## trace=BeforeInsert Q1,T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('overlong Code', 'error:The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ|StringLengthExceeded ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><Items xmlns:p="urn:xp">  <Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>  </Item></Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:0:0:false::;S0=s:0:0:false::; ## trace=BeforeInsert E1,T.OnInsert E1,Sub.AfterInsert E1,AfterInsert E1,');
        Observer.Verify();
    end;







    [Test]
    procedure AttributeLayout_AllPrefixed()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Item: Text;
        Exported: Text;
    begin
        Item := '<p:Item Code=''Q1''>' + H.El('p', 'Name', 'n') + '</p:Item>';
        Observer.Observe('good', H.Import(74167, H.Root('p', H.DeclP(), Item)));
        Observer.Observe('two rows', H.Import(74167, H.Root('p', H.DeclP(), Item + Item.Replace('Q1', 'Q2'))));
        Observer.Observe('prefixed attribute', H.Import(74167, H.Root('p', H.DeclP(), Item.Replace('Code=', 'p:Code='))));
        Observer.Observe('good then p:Bad', H.Import(74167, H.Root('p', H.DeclP(), Item + '<p:Bad/>')));
        Observer.Observe('good then plain Item', H.Import(74167, H.Root('p', H.DeclP(), Item + '<Item Code=''Q2''>' + H.El('p', 'Name', 'n') + '</Item>')));
        Observer.Observe('good then row, attribute missing', H.Import(74167, H.Root('p', H.DeclP(), Item + '<p:Item>' + H.El('p', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('good then row, plain Name', H.Import(74167, H.Root('p', H.DeclP(), Item + '<p:Item Code=''Q2''>' + H.El('', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('plain Name', H.Import(74167, H.Root('p', H.DeclP(), '<p:Item Code=''Q1''>' + H.El('', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('unknown attribute on the row', H.Import(74167, H.Root('p', H.DeclP(), '<p:Item Code=''Q1'' foo=''x''>' + H.El('p', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('p bound to urn:other on the row', H.Import(74167, H.Root('p', H.DeclP(), '<p:Item xmlns:p=''urn:other'' Code=''Q1''>' + H.El('p', 'Name', 'n') + '</p:Item>')));
        Observer.Observe('overlong attribute', H.Import(74167, H.Root('p', H.DeclP(), '<p:Item Code=''ABCDEFGHIJKLMNOPQRSTUVWXYZ''>' + H.El('p', 'Name', 'n') + '</p:Item>')));
        Exported := H.ExportText(74167);
        Observer.Observe('export', Exported);
        Observer.Observe('reimport of export', H.Reimport(74167, Exported));
        Observer.Expect('good', 'ok ## rows=Q1=n:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('two rows', 'ok ## rows=Q1=n:0:0:false::;Q2=n:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,T.OnInsert Q2,Sub.AfterInsert Q2,AfterInsert Q2,');
        Observer.Expect('prefixed attribute', 'error:Imported XML cannot validate with the schema: The ''urn:xp:Code'' attribute is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('good then p:Bad', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('good then plain Item', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('good then row, attribute missing', 'error:Imported XML cannot validate with the schema: The required attribute ''Code'' is missing.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('good then row, plain Name', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=T.OnInsert Q1,Sub.AfterInsert Q1,AfterInsert Q1,');
        Observer.Expect('plain Name', 'error:Imported XML cannot validate with the schema: The element ''Item'' in namespace ''urn:xp'' has invalid child element ''Name''. List of possible elements expected: ''Name'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('unknown attribute on the row', 'error:Imported XML cannot validate with the schema: The ''foo'' attribute is not declared.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('p bound to urn:other on the row', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Item'' in namespace ''urn:other''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('overlong attribute', 'error:The length of the string is 26, but it must be less than or equal to 20 characters. Value: ABCDEFGHIJKLMNOPQRSTUVWXYZ|StringLengthExceeded ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('export', '<?xml version="1.0" encoding="UTF-16" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item Code="E1">    <p:Name>en</p:Name>  </p:Item></p:Items>');
        Observer.Expect('reimport of export', 'ok ## rows=E1=en:0:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,AfterInsert E1,');
        Observer.Verify();
    end;







    [Test]
    procedure PortFacts_Encoding_RequestPage_InitTrigger()
    var
        Observer: Codeunit "Probe Observer";
        H: Codeunit "LT XpW Helper";
        Exported: Text;
    begin
        Observer.Observe('encoding declared, good', H.Import(74168, H.Good(2)));
        Observer.Observe('encoding declared, x prefix', H.Import(74168, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Observer.Observe('encoding declared, UTF-16 document', H.ImportRun(74168, 1, H.Good(2), true));
        Exported := H.ExportTextEnc(74168, TextEncoding::UTF8);
        Observer.Observe('encoding declared, export', Exported);
        Observer.Observe('encoding declared, reimport', H.ImportRun(74168, 1, Exported, false));
        Observer.Observe('request page, good', H.Import(74169, H.Good(2)));
        Observer.Observe('request page, x prefix', H.Import(74169, '<x:Items xmlns:x=''urn:xp''>' + H.Item3('x', 'x', 'x', 'x', 'A1', 'a', '1') + '</x:Items>'));
        Observer.Observe('init trigger, good', H.Import(74170, H.Good(2)));
        Observer.Observe('init trigger, error after 1 good', H.Import(74170, H.GoodThen(1, '<p:Bad/>')));
        Observer.Observe('init trigger, undeclared prefix', H.Import(74170, '<p:Items>' + H.ItemP('A1', 'a', '1') + '</p:Items>'));
        Observer.Expect('encoding declared, good', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,');
        Observer.Expect('encoding declared, x prefix', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('encoding declared, UTF-16 document', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,');
        Observer.Expect('encoding declared, export', '<?xml version="1.0" encoding="UTF-8" standalone="no"?><p:Items xmlns:p="urn:xp">  <p:Item>    <p:Code>E1</p:Code>    <p:Name>en</p:Name>    <p:Qty>3</p:Qty>  </p:Item></p:Items>');
        Observer.Expect('encoding declared, reimport', 'ok ## rows=E1=en:3:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert E1,Sub.AfterInsert E1,');
        Observer.Expect('request page, good', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,');
        Observer.Expect('request page, x prefix', 'error:The element <Items> cannot be found in the object description.|XmlPortElementNotFound ## rows=S0=s:0:0:false::; ## trace=');
        Observer.Expect('init trigger, good', 'ok ## rows=R1=n1:1:0:false::;R2=n2:2:0:false::;S0=s:0:0:false::; ## trace=InitXmlPort,PreXmlPort,T.OnInsert R1,Sub.AfterInsert R1,T.OnInsert R2,Sub.AfterInsert R2,PostXmlPort,');
        Observer.Expect('init trigger, error after 1 good', 'error:Imported XML cannot validate with the schema: The element ''Items'' in namespace ''urn:xp'' has invalid child element ''Bad'' in namespace ''urn:xp''. List of possible elements expected: ''Item'' in namespace ''urn:xp''.|XmlPortInvalidXml ## rows=S0=s:0:0:false::; ## trace=InitXmlPort,PreXmlPort,T.OnInsert R1,Sub.AfterInsert R1,');
        Observer.Expect('init trigger, undeclared prefix', 'error:''p'' is an undeclared prefix. Line 1, position 2.|XmlPortImport:Xml ## rows=S0=s:0:0:false::; ## trace=InitXmlPort,PreXmlPort,');
        Observer.Verify();
    end;






}
