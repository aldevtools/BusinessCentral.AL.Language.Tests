// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-setvalue-method
// Scope: in-scope
// Fixtures used: none (own tables 69914 and 69915, pages 69727 - 69730, codeunit 69309; ViewModeSetValue.al's table, log and pages)
//   (writer TVM)
// local object: the key shape and the tables' and controls' triggers are under test
// Probe: al-runner issue 10754. ViewModeSetValue.al shows that BC leaves the key field of a stored row as it was on every route.
//   These cells vary what makes a field that key field (composite, type, secondary key), the triggers on it, a new row, a part
//   row, and overlong text in a field outside the key.
// Log: t = table OnValidate of the key, p = page control OnValidate, n = table OnRename.

table 69914 "TVM Pair"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; K1; Code[10]) { }
        field(2; K2; Integer) { }
        field(3; Name; Text[30]) { }
    }
    keys
    {
        key(PK; K1, K2) { Clustered = true; }
        key(ByName; Name) { }
    }

    trigger OnRename()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('n');
    end;
}

table 69915 "TVM Keyed"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Id; Code[10])
        {
            trigger OnValidate()
            var
                Log: Codeunit "TVM Log";
            begin
                Log.Add('t');
            end;
        }
        field(2; Name; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnRename()
    var
        Log: Codeunit "TVM Log";
    begin
        Log.Add('n');
    end;
}

page 69727 "TVM Pair Card"
{
    PageType = Card;
    SourceTable = "TVM Pair";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(K1Ctl; Rec.K1) { ApplicationArea = All; }
            field(K2Ctl; Rec.K2) { ApplicationArea = All; }
            field(NameCtl; Rec.Name) { ApplicationArea = All; }
        }
    }
}

page 69728 "TVM Keyed Card"
{
    PageType = Card;
    SourceTable = "TVM Keyed";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id) { ApplicationArea = All; }
        }
    }
}

page 69729 "TVM Keyed Card Trigger"
{
    PageType = Card;
    SourceTable = "TVM Keyed";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(IdCtl; Rec.Id)
            {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "TVM Log";
                    begin
                        Log.Add('p');
                    end;
                }
        }
    }
}

page 69730 "TVM Stored Card Key Trigger"
{
    PageType = Card;
    SourceTable = "TVM Row";
    ApplicationArea = All;
    UsageCategory = None;

    layout
    {
        area(Content)
        {
            field(HostNo; Rec."No.")
            {
                    ApplicationArea = All;

                    trigger OnValidate()
                    var
                        Log: Codeunit "TVM Log";
                    begin
                        Log.Add('p');
                    end;
                }
        }
    }
}

codeunit 69309 "TVM Key Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Log: Codeunit "TVM Log";

    local procedure Initialize()
    var
        Row: Record "TVM Row";
        Pair: Record "TVM Pair";
        Keyed: Record "TVM Keyed";
    begin
        Row.DeleteAll();
        Pair.DeleteAll();
        Keyed.DeleteAll();
        Log.Clear();
    end;

    local procedure Fill()
    var
        Row: Record "TVM Row";
    begin
        Log.Fill(Row);
    end;

    local procedure SeedPair()
    var
        Pair: Record "TVM Pair";
    begin
        Pair.K1 := 'H';
        Pair.K2 := 1;
        Pair.Name := 'name';
        Pair.Insert();
    end;

    local procedure SeedKeyed()
    var
        Keyed: Record "TVM Keyed";
    begin
        Keyed.Id := 'H';
        Keyed.Name := 'name';
        Keyed.Insert();
    end;

    local procedure Rows(): Text
    var
        Row: Record "TVM Row";
        Result: Text;
    begin
        if Row.FindSet() then
            repeat
                Result += Row."No." + '/' + Row.Name + ',';
            until Row.Next() = 0;
        exit(Result);
    end;

    local procedure Pairs(): Text
    var
        Pair: Record "TVM Pair";
        Result: Text;
    begin
        if Pair.FindSet() then
            repeat
                Result += Pair.K1 + '/' + Format(Pair.K2) + '/' + Pair.Name + ',';
            until Pair.Next() = 0;
        exit(Result);
    end;

    local procedure Keyeds(): Text
    var
        Keyed: Record "TVM Keyed";
        Result: Text;
    begin
        if Keyed.FindSet() then
            repeat
                Result += Keyed.Id + '/' + Keyed.Name + ',';
            until Keyed.Next() = 0;
        exit(Result);
    end;

    [Test]
    procedure M_Edit_K1Ctl_Other()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_Edit_K1Ctl_Long()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_Edit_K2Ctl_Other()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, '2'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_Edit_K2Ctl_Long()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, 'abc'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_Edit_NameCtl_Other()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure N_Edit_IdCtl_Other()
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure N_Edit_IdCtl_Long()
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure N_Edit_IdCtl_Same()
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure O_Edit_IdCtl_Other()
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure O_Edit_IdCtl_Long()
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure O_Edit_IdCtl_Same()
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure P_Edit_HostNo_Other()
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure P_Edit_HostNo_Long()
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure C_Edit_PartNoCtl_Other()
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Lines.NoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNoCtlPart(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure C_Edit_PartNameCtl_Other()
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.Lines.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNameCtlPart(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure B_Edit_NameCtl_LongAtClose()
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardNameCtl(P, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ01234'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure B_Edit_CodeCtl_Long()
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.CodeCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardCodeCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.CodeCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_View_K1Ctl_Other()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_View_K1Ctl_Long()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K1Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK1Ctl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K1Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_View_K2Ctl_Other()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, '2'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_View_K2Ctl_Long()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.K2Ctl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardK2Ctl(P, 'abc'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.K2Ctl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure M_View_NameCtl_Other()
    var
        P: TestPage "TVM Pair Card";
        Seen: Text;
    begin
        Initialize();
        SeedPair();
        P.OpenView();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetPairCardNameCtl(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Pairs();
        P.Close();
        Seen += ';closed=' + Pairs() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure N_View_IdCtl_Other()
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure N_View_IdCtl_Long()
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure N_View_IdCtl_Same()
    var
        P: TestPage "TVM Keyed Card";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure O_View_IdCtl_Other()
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure O_View_IdCtl_Long()
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure O_View_IdCtl_Same()
    var
        P: TestPage "TVM Keyed Card Trigger";
        Seen: Text;
    begin
        Initialize();
        SeedKeyed();
        P.OpenView();
        Seen := 'ed=' + Format(P.IdCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetKeyedCardTriggerIdCtl(P, 'H'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.IdCtl.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Keyeds();
        P.Close();
        Seen += ';closed=' + Keyeds() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure P_View_HostNo_Other()
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenView();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure P_View_HostNo_Long()
    var
        P: TestPage "TVM Stored Card Key Trigger";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenView();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardKeyTriggerHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure C_View_PartNoCtl_Other()
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Lines.NoCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNoCtlPart(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NoCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure C_View_PartNameCtl_Other()
    var
        P: TestPage "TVM Temp Card With Part";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.Lines.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardWithPartNameCtlPart(P, 'Other'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.Lines.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCardWithPart(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure B_View_NameCtl_LongAtClose()
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.NameCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardNameCtl(P, 'ABCDEFGHIJKLMNOPQRSTUVWXYZ01234'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.NameCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure B_View_CodeCtl_Long()
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenView();
        Seen := 'ed=' + Format(P.CodeCtl.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardCodeCtl(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.CodeCtl.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure D_New_HostNo_Other()
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure D_EditNew_HostNo_Other()
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure B_New_HostNo_Other()
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure D_New_HostNo_Long()
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure D_EditNew_HostNo_Long()
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        Fill();
        P.OpenEdit();
        P.New();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseStoredCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure B_New_HostNo_Long()
    var
        P: TestPage "TVM Temp Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenNew();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetTempCardHostNo(P, 'ABCDEFGHIJK'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        ClearLastError();
        Seen += ';close=' + Format(TryCloseTempCard(P)) + '/' + GetLastErrorText();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [Test]
    procedure D_Edit_EmptyTable_HostNo_Other()
    var
        P: TestPage "TVM Stored Card";
        Seen: Text;
    begin
        Initialize();
        P.OpenEdit();
        Seen := 'ed=' + Format(P.HostNo.Editable());
        ClearLastError();
        Seen += ';ok=' + Format(TrySetStoredCardHostNo(P, 'K'));
        Seen += ';err=' + GetLastErrorText() + ';value=' + P.HostNo.Value() + ';log=' + Log.Dump();
        Seen += ';rows=' + Rows();
        P.Close();
        Seen += ';closed=' + Rows() + ';endlog=' + Log.Dump();
        if Seen <> '' then
            Error('%1', Seen);
    end;

    [TryFunction]
    local procedure TrySetKeyedCardIdCtl(var P: TestPage "TVM Keyed Card"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetKeyedCardTriggerIdCtl(var P: TestPage "TVM Keyed Card Trigger"; Value: Text)
    begin
        P.IdCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetPairCardK1Ctl(var P: TestPage "TVM Pair Card"; Value: Text)
    begin
        P.K1Ctl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetPairCardK2Ctl(var P: TestPage "TVM Pair Card"; Value: Text)
    begin
        P.K2Ctl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetPairCardNameCtl(var P: TestPage "TVM Pair Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetStoredCardHostNo(var P: TestPage "TVM Stored Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetStoredCardKeyTriggerHostNo(var P: TestPage "TVM Stored Card Key Trigger"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardCodeCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.CodeCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardHostNo(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.HostNo.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardNameCtl(var P: TestPage "TVM Temp Card"; Value: Text)
    begin
        P.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardWithPartNameCtlPart(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.Lines.NameCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TrySetTempCardWithPartNoCtlPart(var P: TestPage "TVM Temp Card With Part"; Value: Text)
    begin
        P.Lines.NoCtl.SetValue(Value);
    end;

    [TryFunction]
    local procedure TryCloseStoredCard(var P: TestPage "TVM Stored Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempCard(var P: TestPage "TVM Temp Card")
    begin
        P.Close();
    end;

    [TryFunction]
    local procedure TryCloseTempCardWithPart(var P: TestPage "TVM Temp Card With Part")
    begin
        P.Close();
    end;
}
