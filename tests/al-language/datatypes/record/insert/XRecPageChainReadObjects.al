// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-table-ext-object
// Scope: in-scope
// local object: table extension triggers and field triggers on Location are what is under test
// Objects of XRecPageChainReadTests.al (al-runner issue 11090): a Location table extension whose OnAfterInsert and OnAfterDelete
// validate a field, act on Rec or pass Rec to codeunits, and the codeunits that read xRec of the table extension procedure.
// Every trigger does nothing unless a test of "LT XPR Tests" set a mode in "LT XPR Log".

codeunit 54230 "LT XPR Log"
{
    SingleInstance = true;

    var
        Lines: List of [Text];
        Mode: Text;

    procedure Add(Line: Text)
    begin
        Lines.Add(Line);
    end;

    procedure Dump(): Text
    var
        L: Text;
        T: Text;
    begin
        foreach L in Lines do
            T += L + ' ## ';
        exit(T);
    end;

    procedure Reset()
    begin
        Clear(Lines);
        Mode := '';
    end;

    procedure SetMode(NewMode: Text)
    begin
        Mode := NewMode;
    end;

    procedure Kind(): Text
    begin
        if Mode <> '' then
            exit(Mode.Split(':').Get(1));
    end;

    procedure Use(): Text
    begin
        if Mode.Contains(':') then
            exit(Mode.Split(':').Get(2));
    end;
}

codeunit 54231 "LT XPR Chain"
{
    procedure Read(var Loc: Record Location)
    var
        Log: Codeunit "LT XPR Log";
    begin
        Log.Add('cu rp=' + Loc.ReadXRecXpr());
    end;

    procedure Two(var Loc: Record Location)
    var
        Chain2: Codeunit "LT XPR Chain 2";
    begin
        Chain2.Read(Loc);
    end;

    procedure ViaLocal(var Loc: Record Location)
    begin
        Inner(Loc);
    end;

    local procedure Inner(var Loc: Record Location)
    var
        Log: Codeunit "LT XPR Log";
    begin
        Log.Add('local rp=' + Loc.ReadXRecXpr());
    end;

    procedure Three(var Loc: Record Location)
    var
        Chain2: Codeunit "LT XPR Chain 2";
    begin
        Chain2.Mid(Loc);
    end;

    procedure ActThenRead(var Loc: Record Location; Act: Text)
    var
        Log: Codeunit "LT XPR Log";
    begin
        case Act of
            'modify':
                Loc.Modify();
            'get':
                Loc.Get(Loc.Code);
            'init':
                Loc.Init();
            'setrange':
                Loc.SetRange(Name, 'ZZ');
            'assign':
                Loc.Name := 'ASG';
        end;
        Log.Add('cu-act rp=' + Loc.ReadXRecXpr() + ' r=' + Loc.Code + '|' + Loc.Name + ' rf=[' + Loc.GetFilters() + ']');
    end;

    procedure NoRead(var Loc: Record Location)
    var
        Log: Codeunit "LT XPR Log";
    begin
        Log.Add('noread ' + Loc.NoXRec());
    end;
}

codeunit 54232 "LT XPR Chain 2"
{
    procedure Read(var Loc: Record Location)
    var
        Log: Codeunit "LT XPR Log";
    begin
        Log.Add('cu2 rp=' + Loc.ReadXRecXpr());
    end;

    procedure Mid(var Loc: Record Location)
    begin
        Inner(Loc);
    end;

    local procedure Inner(var Loc: Record Location)
    var
        Log: Codeunit "LT XPR Log";
    begin
        Log.Add('cu2 local rp=' + Loc.ReadXRecXpr());
    end;
}

interface "LT XPR IChain"
{
    procedure Read(var Loc: Record Location);
}

codeunit 54233 "LT XPR Chain Impl" implements "LT XPR IChain"
{
    procedure Read(var Loc: Record Location)
    var
        Log: Codeunit "LT XPR Log";
    begin
        Log.Add('iface rp=' + Loc.ReadXRecXpr());
    end;
}

codeunit 54234 "LT XPR Subs"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Table, Database::Location, 'OnBeforeValidateEvent', 'LT XPR Chain S', false, false)]
    local procedure BeforeS(var Rec: Record Location; var xRec: Record Location; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT XPR Log";
    begin
        if Log.Kind() = 'v' then
            Log.Add('SB x=' + xRec.Code + '|' + xRec.Name + '|' + Format(xRec."Name 2" = '') + ' r=' + Rec.Code + '|' + Rec.Name);
    end;

    [EventSubscriber(ObjectType::Table, Database::Location, 'OnAfterValidateEvent', 'LT XPR Chain S', false, false)]
    local procedure AfterS(var Rec: Record Location; var xRec: Record Location; CurrFieldNo: Integer)
    var
        Log: Codeunit "LT XPR Log";
    begin
        if Log.Kind() = 'v' then
            Log.Add('SA x=' + xRec.Code + '|' + xRec.Name + '|' + Format(xRec."Name 2" = '') + ' r=' + Rec.Code + '|' + Rec.Name);
    end;
}

tableextension 54236 "LT XPR Location Ext" extends Location
{
    fields
    {
        field(54210; "LT XPR Chain"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT XPR Log";
                Chain: Codeunit "LT XPR Chain";
                Old: Record Location;
            begin
                case Log.Use() of
                    'read':
                        Log.Add('V x=' + ShowX());
                    'copy':
                        begin
                            Old := xRec;
                            Log.Add('V copy=' + Old.Code + '|' + Old.Name + '|' + Format(Old."Name 2" = '') + ' f=[' + Old.GetFilters() + ']');
                        end;
                    'write':
                        begin
                            xRec.Name := 'W';
                            Log.Add('V xw=' + ShowX() + ' r=' + Show());
                        end;
                    'getfilters':
                        Log.Add('V xf=[' + xRec.GetFilters() + ']');
                    'getposition':
                        Log.Add('V xp=' + xRec.GetPosition());
                    'find':
                        Log.Add('V find=' + Format(xRec.Find('=')) + ' x=' + ShowX());
                    'setrange':
                        begin
                            xRec.SetRange(Name, 'Q');
                            Log.Add('V xf=[' + xRec.GetFilters() + '] rf=[' + Rec.GetFilters() + ']');
                        end;
                    'init':
                        begin
                            xRec.Init();
                            Log.Add('V xinit=' + ShowX());
                        end;
                    'assignx':
                        begin
                            Old.Code := 'O';
                            Old.Name := 'OTHER';
                            xRec := Old;
                            Log.Add('V xassign=' + ShowX());
                        end;
                end;
                if Log.Kind() = 'vc' then
                    Chain.Read(Rec);
            end;
        }
        field(54211; "LT XPR Chain X"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT XPR Log";
            begin
                Log.Add('VX r=' + Show() + ' x=' + ShowX() + ' rf=[' + Rec.GetFilters() + ']');
            end;
        }
        field(54212; "LT XPR Chain H"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Chain: Codeunit "LT XPR Chain";
            begin
                Chain.Three(Rec);
            end;
        }
        field(54213; "LT XPR Chain N"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT XPR Log";
            begin
                Log.Add('N r=' + Show());
            end;
        }
        field(54214; "LT XPR Chain S"; Integer)
        {
            DataClassification = SystemMetadata;

            trigger OnValidate()
            var
                Log: Codeunit "LT XPR Log";
            begin
                Log.Add('S r=' + Show());
            end;
        }
    }

    trigger OnBeforeInsert()
    begin
        LogTrigger('BI');
    end;

    trigger OnInsert()
    begin
        LogTrigger('I');
    end;

    trigger OnAfterInsert()
    begin
        LogTrigger('AI');
        Step();
        LogTrigger('AI-end');
    end;

    trigger OnBeforeDelete()
    begin
        LogTrigger('BD');
    end;

    trigger OnDelete()
    begin
        LogTrigger('D');
    end;

    trigger OnAfterDelete()
    begin
        LogTrigger('AD');
        Step();
        LogTrigger('AD-end');
    end;

    local procedure Step()
    var
        Log: Codeunit "LT XPR Log";
        Chain: Codeunit "LT XPR Chain";
        Impl: Codeunit "LT XPR Chain Impl";
        IChain: Interface "LT XPR IChain";
    begin
        case Log.Kind() of
            'v', 'vc':
                if Log.Use() = 'sub' then
                    Validate("LT XPR Chain S", 1)
                else
                    Validate("LT XPR Chain", 1);
            't':
                begin
                    Act(Log.Use());
                    Chain.Read(Rec);
                end;
            'tv':
                begin
                    Act(Log.Use());
                    Validate("LT XPR Chain X", 1);
                end;
            'c':
                Chain.ActThenRead(Rec, Log.Use());
            'h':
                case Log.Use() of
                    '1':
                        Chain.Read(Rec);
                    '2':
                        Chain.Two(Rec);
                    'local':
                        Chain.ViaLocal(Rec);
                    '3':
                        Chain.Three(Rec);
                    'iface':
                        begin
                            IChain := Impl;
                            IChain.Read(Rec);
                        end;
                end;
            'hv':
                Validate("LT XPR Chain H", 1);
            'm':
                case Log.Use() of
                    'val':
                        Validate("LT XPR Chain N", 1);
                    'proc':
                        Chain.NoRead(Rec);
                    'sub':
                        Validate("LT XPR Chain S", 1);
                end;
        end;
    end;

    local procedure Act(What: Text)
    begin
        case What of
            'modify':
                Rec.Modify();
            'get':
                Rec.Get(Rec.Code);
            'init':
                Rec.Init();
            'setrange':
                Rec.SetRange(Name, 'ZZ');
            'assign':
                Rec.Name := 'ASG';
        end;
    end;

    local procedure Show(): Text
    begin
        exit(Code + '|' + "Name" + '|' + Format("Name 2" = ''));
    end;

    local procedure ShowX(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    procedure ReadXRecXpr(): Text
    begin
        exit(xRec.Code + '|' + xRec."Name" + '|' + Format(xRec."Name 2" = ''));
    end;

    procedure NoXRec(): Text
    begin
        exit(Rec.Code);
    end;

    local procedure LogTrigger(Tag: Text)
    var
        Log: Codeunit "LT XPR Log";
        XsmLog: Codeunit "XA XSM Log";
    begin
        if not (Log.Kind() in ['', 'm']) and (Tag in ['AI', 'AI-end', 'AD', 'AD-end']) then
            Log.Add(Tag + ' r=' + Show() + ' x=' + ShowX());
        // XRecTwoExtOneAppTests.al: all six triggers into the log that the other Location extensions write. Only for its own rows
        // (code XTW*), because the tests of "LT XSM Location Ext" assert the whole log.
        if (Log.Kind() = 'two') and (CopyStr(Code, 1, 3) = 'XTW') and (Tag in ['BI', 'I', 'AI', 'BD', 'D', 'AD']) then
            XsmLog.Add('M2.LO.' + Tag + ' r=' + Show() + ' x=' + ShowX());
    end;
}

// singleinstance-shared-on-purpose: "LT XPR Log" is also armed by "LT XTW Tests" (XRecTwoExtOneAppTests.al); every test there and in "LT XPR Tests" resets it first.
