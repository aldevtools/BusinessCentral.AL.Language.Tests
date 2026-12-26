// Scope: in-scope. Fixtures used: Probe Observer (codeunit 69160); writes the Company row 'WB6 OTHER CO' and deletes it again.
// Probe (an outside suite, issue 6924): which record links a Rename moves when the record was moved to another company (ChangeCompany).
// BC versions: 27, 28, 29

table 70023 "WB6 Host"
{
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 70024 "WB6 Host Shared"
{
    DataPerCompany = false;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 70025 "WB6 Host Temp Table"
{
    TableType = Temporary;
    DataClassification = SystemMetadata;
    fields
    {
        field(1; "No."; Integer) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 70068 "WB6 Temp Host Page"
{
    PageType = Card;
    SourceTable = "WB6 Host";
    SourceTableTemporary = true;

    layout
    {
        area(Content)
        {
            field(Result; Result) { ApplicationArea = All; }
        }
    }

    var
        Result: Text;

    trigger OnOpenPage()
    var
        L: Record "Record Link";
    begin
        Rec."No." := 1;
        Rec.Insert();
        Rec.AddLink('wb6:page', 'A');
        Rec.Rename(2);
        L.SetFilter(URL1, 'wb6:*');
        if L.FindSet() then
            repeat
                Result += Format(L."Record ID") + ' ';
            until L.Next() = 0;
    end;
}

codeunit 70101 "WB6 Rename Company Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    local procedure OtherCompany(): Text[30]
    begin
        exit('WB6 OTHER CO');
    end;

    local procedure Initialize(var Home: Record "WB6 Host"; var Other: Record "WB6 Host")
    var
        Company: Record Company;
        L: Record "Record Link";
        Shared: Record "WB6 Host Shared";
    begin
        if not Company.Get(OtherCompany()) then begin
            Company.Init();
            Company.Name := OtherCompany();
            Company.Insert();
            Commit();
        end;
        Home.Reset();
        Home.DeleteAll();
        Other.Reset();
        Other.ChangeCompany(OtherCompany());
        Other.DeleteAll();
        Shared.DeleteAll();
        L.SetFilter(URL1, 'wb6:*');
        L.DeleteAll();
    end;

    local procedure NewOther(var Other: Record "WB6 Host"; No: Integer)
    begin
        Other.Init();
        Other."No." := No;
        Other.Insert();
    end;

    local procedure NewHome(var Home: Record "WB6 Host"; No: Integer)
    begin
        Home.Init();
        Home."No." := No;
        Home.Insert();
    end;

    local procedure Link(RecId: RecordId; Tag: Text; CompanyValue: Text[30])
    var
        L: Record "Record Link";
    begin
        L.Init();
        L."Record ID" := RecId;
        L.URL1 := 'wb6:' + Tag;
        L.Company := CompanyValue;
        L.Insert(true);
    end;

    // every probe link: tag, the key number it hangs on, which company its Company column names
    local procedure Links() T: Text
    var
        L: Record "Record Link";
        Co: Text;
        Rid: Text;
    begin
        L.SetFilter(URL1, 'wb6:*');
        if L.FindSet() then
            repeat
                if L.Company = CompanyName() then
                    Co := 'home'
                else
                    if L.Company = OtherCompany() then
                        Co := 'other'
                    else
                        if L.Company = '' then
                            Co := 'blank'
                        else
                            Co := 'third';
                Rid := Format(L."Record ID");
                Rid := CopyStr(Rid, StrPos(Rid, ':') + 1);
                T += CopyStr(L.URL1, 5) + '@' + Rid + '/' + Co + ' ';
            until L.Next() = 0;
        if T = '' then
            T := 'none';
    end;

    local procedure Has(var R: Record "WB6 Host"): Text
    begin
        exit(Format(R.HasLinks(), 0, 9));
    end;

    [Test]
    procedure Rename_OtherCompany_NoLinks()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        Observer.Observe('ok', Format(Other.Rename(2), 0, 9));
        Observer.Observe('other has 2', Format(Other.Get(2), 0, 9));
        Observer.Observe('links', Links());
        Observer.Expect('ok', 'true');
        Observer.Expect('other has 2', 'true');
        Observer.Expect('links', 'none');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_OneAddedLink()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        Other.AddLink('wb6:a', 'A');
        Observer.Observe('before', Links() + 'has=' + Has(Other));
        Other.Rename(2);
        Observer.Observe('after', Links() + 'has=' + Has(Other));
        Observer.Expect('before', 'a@ 1/other has=true');
        Observer.Expect('after', 'a@ 2/other has=true');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_ManyLinksEveryCompany()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        NewHome(Home, 1);
        Link(Other.RecordId(), 'o1', OtherCompany());
        Link(Other.RecordId(), 'o2', OtherCompany());
        Link(Other.RecordId(), 'o3', OtherCompany());
        Link(Home.RecordId(), 'h1', CompanyName());
        Link(Home.RecordId(), 'h2', CompanyName());
        Link(Other.RecordId(), 'blank', '');
        Link(Other.RecordId(), 'third', 'WB6 NO SUCH CO');
        Other.Rename(2);
        Observer.Observe('after', Links());
        Observer.Observe('has other/home', Has(Other) + Has(Home));
        Observer.Expect('after', 'o1@ 2/other o2@ 2/other o3@ 2/other h1@ 1/home h2@ 1/home blank@ 1/blank third@ 1/third ');
        Observer.Expect('has other/home', 'truetrue');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_TwoLinksTwice()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        Link(Other.RecordId(), 'o1', OtherCompany());
        Link(Other.RecordId(), 'o2', OtherCompany());
        Other.Rename(2);
        Observer.Observe('once', Links());
        Other.Rename(3);
        Observer.Observe('twice', Links());
        Other.Rename(1);
        Observer.Observe('back', Links());
        Observer.Expect('once', 'o1@ 2/other o2@ 2/other ');
        Observer.Expect('twice', 'o1@ 3/other o2@ 3/other ');
        Observer.Expect('back', 'o1@ 1/other o2@ 1/other ');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_OnlyHomeLinks()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        NewHome(Home, 1);
        Home.AddLink('wb6:h', 'H');
        Other.Rename(2);
        Observer.Observe('after', Links() + 'home has=' + Has(Home));
        Observer.Expect('after', 'h@ 1/home home has=true');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_NoteLink()
    var
        Home, Other : Record "WB6 Host";
        L: Record "Record Link";
        O: OutStream;
        I: InStream;
        T: Text;
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        L.Init();
        L."Record ID" := Other.RecordId();
        L.URL1 := 'wb6:note';
        L.Company := OtherCompany();
        L.Type := L.Type::Note;
        L.Description := 'DESC';
        L.Note.CreateOutStream(O);
        O.WriteText('NOTE TEXT');
        L.Insert(true);
        Other.Rename(2);
        L.Reset();
        L.SetRange(URL1, 'wb6:note');
        L.FindFirst();
        L.CalcFields(Note);
        L.Note.CreateInStream(I);
        I.ReadText(T);
        Observer.Observe('links', Links());
        Observer.Observe('kept', Format(L.Type) + '|' + L.Description + '|' + T);
        Observer.Expect('links', 'note@ 2/other ');
        Observer.Expect('kept', 'Note|DESC|NOTE TEXT');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_RunTriggerFalseKeyTaken()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 2);
        NewOther(Other, 1);
        Link(Other.RecordId(), 'o1', OtherCompany());
        Commit();
        asserterror Other.Rename(2);
        Observer.Observe('links', Links());
        Observer.Observe('No', Format(Other."No."));
        Observer.Expect('links', 'o1@ 1/other ');
        Observer.Expect('No', '1');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_ChangeCompanyToOwn()
    var
        Home, Other : Record "WB6 Host";
        Same: Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewHome(Home, 1);
        Link(Home.RecordId(), 'h1', CompanyName());
        Link(Home.RecordId(), 'o1', OtherCompany());
        Same.ChangeCompany(CompanyName());
        Same.Get(1);
        Same.Rename(2);
        Observer.Observe('after', Links());
        Observer.Expect('after', 'h1@ 2/home o1@ 1/other ');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_SharedTable_ChangeCompany()
    var
        Home, Other : Record "WB6 Host";
        S: Record "WB6 Host Shared";
    begin
        Initialize(Home, Other);
        S.ChangeCompany(OtherCompany());
        S."No." := 1;
        S.Insert();
        Link(S.RecordId(), 'h', CompanyName());
        Link(S.RecordId(), 'o', OtherCompany());
        Link(S.RecordId(), 'blank', '');
        S.AddLink('wb6:added', 'A');
        Observer.Observe('before', Links());
        S.Rename(2);
        Observer.Observe('after', Links() + 'has=' + Format(S.HasLinks(), 0, 9));
        Observer.Expect('before', 'h@ 1/home o@ 1/other blank@ 1/blank added@ 1/blank ');
        Observer.Expect('after', 'h@ 2/home o@ 2/other blank@ 2/blank added@ 2/blank has=true');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_RecordRef()
    var
        Home, Other : Record "WB6 Host";
        R: RecordRef;
        K: FieldRef;
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        NewHome(Home, 1);
        Link(Other.RecordId(), 'o1', OtherCompany());
        Link(Home.RecordId(), 'h1', CompanyName());
        R.Open(Database::"WB6 Host", false, OtherCompany());
        K := R.Field(1);
        K.Value := 1;
        R.Find('=');
        R.Rename(2);
        Observer.Observe('open', Links());
        R.Close();
        R.Open(Database::"WB6 Host");
        R.ChangeCompany(OtherCompany());
        K := R.Field(1);
        K.Value := 2;
        R.Find('=');
        R.Rename(3);
        Observer.Observe('changecompany', Links());
        Observer.Expect('open', 'o1@ 2/other h1@ 1/home ');
        Observer.Expect('changecompany', 'o1@ 3/other h1@ 1/home ');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_Temporary()
    var
        Home, Other : Record "WB6 Host";
        T: Record "WB6 Host" temporary;
    begin
        Initialize(Home, Other);
        T.ChangeCompany(OtherCompany());
        T."No." := 1;
        T.Insert();
        Link(T.RecordId(), 'o1', OtherCompany());
        Link(T.RecordId(), 'h1', CompanyName());
        T.Rename(2);
        Observer.Observe('after', Links());
        Observer.Expect('after', 'o1@ 1/other h1@ 1/home ');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_ThenReadAndCopyLinks()
    var
        Home, Other : Record "WB6 Host";
        Other2: Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        Other.AddLink('wb6:a', 'A');
        Link(Other.RecordId(), 'o2', OtherCompany());
        Other.Rename(2);
        NewHome(Home, 7);
        Home.CopyLinks(Other);
        Observer.Observe('copy home', Links() + 'has=' + Has(Home));
        Other2.ChangeCompany(OtherCompany());
        NewOther(Other2, 8);
        Other2.CopyLinks(Other);
        Observer.Observe('copy other', Links() + 'has=' + Has(Other2));
        Other.DeleteLinks();
        Observer.Observe('deleted', Links() + 'has=' + Has(Other));
        Observer.Expect('copy home', 'a@ 2/other o2@ 2/other a@ 7/home o2@ 7/home has=true');
        Observer.Expect('copy other', 'a@ 2/other o2@ 2/other a@ 7/home o2@ 7/home a@ 8/other o2@ 8/other has=true');
        Observer.Expect('deleted', 'a@ 7/home o2@ 7/home a@ 8/other o2@ 8/other has=false');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_HomeTemporary_Links()
    var
        Home, Other : Record "WB6 Host";
        T: Record "WB6 Host" temporary;
    begin
        Initialize(Home, Other);
        T."No." := 1;
        T.Insert();
        Link(T.RecordId(), 'h1', CompanyName());
        T.Rename(2);
        Observer.Observe('after', Links());
        Observer.Expect('after', 'h1@ 1/home ');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_OtherCompany_ErrorAfter_RolledBack()
    var
        Home, Other : Record "WB6 Host";
    begin
        Initialize(Home, Other);
        NewOther(Other, 1);
        Link(Other.RecordId(), 'o1', OtherCompany());
        Commit();
        asserterror begin
            Other.Rename(2);
            Error('rollback');
        end;
        Observer.Observe('error', GetLastErrorText());
        Observer.Expect('error', 'rollback');
        Observer.Observe('links', Links());
        Observer.Expect('links', 'o1@ 1/other ');
        Observer.Verify();
    end;

    [Test]
    procedure Rename_Temporary_Kinds()
    var
        Home, Other: Record "WB6 Host";
        T: Record "WB6 Host" temporary;
        S: Record "WB6 Host Shared" temporary;
        TT: Record "WB6 Host Temp Table";
        R: RecordRef;
    begin
        Initialize(Home, Other);
        T."No." := 1;
        T.Insert();
        Link(T.RecordId(), 'h1', CompanyName());
        R.GetTable(T);
        R.Rename(2);
        Observer.Observe('recordref', Links());
        Observer.Expect('recordref', 'h1@ 1/home ');
        R.Close();
        Initialize(Home, Other);
        S."No." := 1;
        S.Insert();
        Link(S.RecordId(), 'h1', CompanyName());
        S.Rename(2);
        Observer.Observe('shared', Links());
        Observer.Expect('shared', 'h1@ 1/home ');
        Initialize(Home, Other);
        TT."No." := 1;
        TT.Insert();
        Link(TT.RecordId(), 'h1', CompanyName());
        TT.Rename(2);
        Observer.Observe('table type', Links());
        Observer.Expect('table type', 'h1@ 1/home ');
        Initialize(Home, Other);
        TT.DeleteAll();
        TT.ChangeCompany(OtherCompany());
        TT."No." := 1;
        TT.Insert();
        Link(TT.RecordId(), 'o1', OtherCompany());
        R.GetTable(TT);
        R.Rename(2);
        Observer.Observe('table type other', Links());
        Observer.Expect('table type other', 'o1@ 1/other ');
        Observer.Verify();
    end;

    [Test]
    [HandlerFunctions('TempHostPageHandler')]
    procedure Rename_TemporaryPage()
    var
        Home, Other: Record "WB6 Host";
    begin
        Initialize(Home, Other);
        Commit();
        Page.RunModal(Page::"WB6 Temp Host Page");
        Observer.Verify();
    end;

    [ModalPageHandler]
    procedure TempHostPageHandler(var Pg: TestPage "WB6 Temp Host Page")
    begin
        Observer.Observe('page', Pg.Result.Value());
        Observer.Expect('page', 'WB6 Host: 1 ');
    end;

    [Test]
    procedure Zz_DeleteTheOtherCompany()
    var
        Company: Record Company;
        L: Record "Record Link";
    begin
        L.SetFilter(URL1, 'wb6:*');
        L.DeleteAll();
        if Company.Get(OtherCompany()) then
            Company.Delete();
        Commit();
        Observer.Observe('company left', Format(Company.Get(OtherCompany()), 0, 9));
        Observer.Expect('company left', 'false');
        Observer.Verify();
    end;
}
