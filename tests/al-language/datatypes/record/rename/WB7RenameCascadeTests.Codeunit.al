// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-rename-method
// Scope: in-scope. Fixtures: WB7RenameCascadeFixtures.al; writes the Company row 'WB7 OTHER CO' and deletes it again.
// Probe (an outside suite, issue 6924): what a Rename of a record in another company (ChangeCompany, RecordRef.Open) does to
// related rows and record links, and which triggers and events run.
// Observed with a standalone app, 42 tests, content hash 522470c3493d (runs "standalone-probe-12219-*-522470c3493d"):
// BC 28.5 and 29.0 gave the same result in all 42. BC 27 is measured by CI.
// The 12 Blob_* tests came later (2026-12-29) and are not part of those 42. This file names no local run for them: the corpus CI run is
// their evidence for every version. len is what Blob.Length() returns; 15 is read before CalcFields, 9 after it.
// Facts:
//   - The related per-company rows follow in the company of the renamed record only. Shared related rows follow.
//   - A rename of a shared parent changes the related rows of every company.
//   - The triggers and events of the parent run in the session company; CurrentCompany() names the record's company.
//   - An error in any of them rolls the whole rename back.
//   - Record links of the renamed rows move by their Company column.
// BC versions: 27, 28, 29

codeunit 70032 "WB7 Rename Cascade Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;
        LogMgt: Codeunit "WB7 Log Mgt";

    local procedure Initialize()
    var
        Company: Record Company;
    begin
        if not Company.Get(LogMgt.OtherCompany()) then begin
            Company.Init();
            Company.Name := LogMgt.OtherCompany();
            Company.Insert();
            Commit();
        end;
        DeleteRows(CompanyName());
        DeleteRows(LogMgt.OtherCompany());
        Commit();
    end;

    local procedure DeleteRows(C: Text)
    var
        P: Record "WB7 Parent";
        PS: Record "WB7 Parent Shared";
        Ch: Record "WB7 Child";
        CK: Record "WB7 Child Key";
        CA: Record "WB7 Child Arms";
        CS: Record "WB7 Child Shared";
        SC: Record "WB7 SChild";
        SS: Record "WB7 SChild Shared";
        SK: Record "WB7 SChild Key";
        CSK: Record "WB7 Child Shared Key";
        Lg: Record "WB7 Log";
        Side: Record "WB7 Side";
        L: Record "Record Link";
    begin
        P.ChangeCompany(C);
        P.DeleteAll();
        Ch.ChangeCompany(C);
        Ch.DeleteAll();
        CK.ChangeCompany(C);
        CK.DeleteAll();
        CA.ChangeCompany(C);
        CA.DeleteAll();
        SC.ChangeCompany(C);
        SC.DeleteAll();
        Side.ChangeCompany(C);
        Side.DeleteAll();
        SK.ChangeCompany(C);
        SK.DeleteAll();
        CSK.DeleteAll();
        PS.DeleteAll();
        CS.DeleteAll();
        SS.DeleteAll();
        Lg.DeleteAll();
        L.SetFilter(URL1, 'wb7:*');
        L.DeleteAll();
    end;

    local procedure Parent(C: Text; No: Code[20]; Name: Text[30])
    var
        P: Record "WB7 Parent";
    begin
        P.ChangeCompany(C);
        P.Init();
        P."No." := No;
        P.Name := Name;
        P.Kind := 1;
        P.Insert();
    end;

    local procedure Parents(Name: Text[30])
    begin
        Parent(CompanyName(), 'A', Name);
        Parent(LogMgt.OtherCompany(), 'A', Name);
    end;

    // the per-company related rows of one company, all refer to 'A'
    local procedure Children(C: Text)
    var
        Ch: Record "WB7 Child";
        CK: Record "WB7 Child Key";
        CA: Record "WB7 Child Arms";
    begin
        Ch.ChangeCompany(C);
        Ch.E := 1;
        Ch.Ref := 'A';
        Ch.Insert();
        Ch.E := 2;
        Ch.Insert();
        CK.ChangeCompany(C);
        CK.Ref := 'A';
        CK.Line := 1;
        CK.Insert();
        CA.ChangeCompany(C);
        CA.E := 1;
        CA.Type := 1;
        CA.NoVal := 'A';
        CA.CondRef := 'A';
        CA.WhereRef := 'A';
        CA.WhereNot := 'A';
        CA.Insert();
        CA.E := 2;
        CA.Type := 0;
        CA.Insert();
    end;

    local procedure SharedChild()
    var
        CS: Record "WB7 Child Shared";
    begin
        CS.E := 1;
        CS.Ref := 'A';
        CS.Insert();
    end;

    local procedure Companies(Where: Text) L: List of [Text]
    begin
        if Where in ['home', 'both'] then
            L.Add(CompanyName());
        if Where in ['other', 'both'] then
            L.Add(LogMgt.OtherCompany());
    end;

    local procedure Fill(Where: Text)
    var
        C: Text;
    begin
        foreach C in Companies(Where) do
            Children(C);
        SharedChild();
    end;

    // route: cc = ChangeCompany(other), rr = RecordRef.Open(.., other), own = ChangeCompany(session company)
    local procedure DoRename(Route: Text; NewNo: Code[20]) Done: Boolean
    var
        P: Record "WB7 Parent";
        R: RecordRef;
        K: FieldRef;
    begin
        case Route of
            'cc':
                begin
                    P.ChangeCompany(LogMgt.OtherCompany());
                    P.Get('A');
                    Done := P.Rename(NewNo);
                end;
            'own':
                begin
                    P.ChangeCompany(CompanyName());
                    P.Get('A');
                    Done := P.Rename(NewNo);
                end;
            'rr':
                begin
                    R.Open(Database::"WB7 Parent", false, LogMgt.OtherCompany());
                    K := R.Field(1);
                    K.SetRange('A');
                    R.FindFirst();
                    Done := R.Rename(NewNo);
                end;
        end;
    end;

    // the keys of the parent rows of one company, in key order
    local procedure AssertParents(C: Text; Expected: Text)
    var
        P: Record "WB7 Parent";
        Keys: Text;
    begin
        P.ChangeCompany(C);
        if P.FindSet() then
            repeat
                Keys += P."No.";
            until P.Next() = 0;
        Assert.AreEqual(Expected, Keys, 'parent keys in ' + LogMgt.Co(C));
    end;

    local procedure AssertChildRefs(C: Text; Expected: Code[20])
    var
        Ch: Record "WB7 Child";
        CK: Record "WB7 Child Key";
    begin
        Ch.ChangeCompany(C);
        Assert.AreEqual(2, Ch.Count(), 'child rows in ' + LogMgt.Co(C));
        Ch.Get(1);
        Assert.AreEqual(Expected, Ch.Ref, 'first child in ' + LogMgt.Co(C));
        Ch.Get(2);
        Assert.AreEqual(Expected, Ch.Ref, 'second child in ' + LogMgt.Co(C));
        CK.ChangeCompany(C);
        Assert.AreEqual(1, CK.Count(), 'child rows with the reference in the key in ' + LogMgt.Co(C));
        CK.FindFirst();
        Assert.AreEqual(Expected, CK.Ref, 'key field reference in ' + LogMgt.Co(C));
    end;

    local procedure AssertArms(C: Text; E: Integer; NoVal: Code[20]; CondRef: Code[20]; WhereRef: Code[20]; WhereNot: Code[20])
    var
        CA: Record "WB7 Child Arms";
    begin
        CA.ChangeCompany(C);
        CA.Get(E);
        Assert.AreEqual(NoVal, CA.NoVal, 'ValidateTableRelation=false in ' + LogMgt.Co(C) + ' row ' + Format(E));
        Assert.AreEqual(CondRef, CA.CondRef, 'if (Type=1) in ' + LogMgt.Co(C) + ' row ' + Format(E));
        Assert.AreEqual(WhereRef, CA.WhereRef, 'where (Kind=1) in ' + LogMgt.Co(C) + ' row ' + Format(E));
        Assert.AreEqual(WhereNot, CA.WhereNot, 'where (Kind=2) in ' + LogMgt.Co(C) + ' row ' + Format(E));
    end;

    // every related row of the company still holds 'A'
    local procedure AssertRelatedKept(C: Text)
    begin
        AssertChildRefs(C, 'A');
        AssertArms(C, 1, 'A', 'A', 'A', 'A');
        AssertArms(C, 2, 'A', 'A', 'A', 'A');
    end;

    // the related rows of the company follow the rename to 'B'; row 1 has Type 1, row 2 has Type 0, the parent has Kind 1
    local procedure AssertRelatedFollowed(C: Text)
    begin
        AssertChildRefs(C, 'B');
        AssertArms(C, 1, 'A', 'B', 'B', 'A');
        AssertArms(C, 2, 'A', 'A', 'B', 'A');
    end;

    local procedure AssertNoRelated(C: Text)
    var
        Ch: Record "WB7 Child";
        CK: Record "WB7 Child Key";
        CA: Record "WB7 Child Arms";
    begin
        Ch.ChangeCompany(C);
        CK.ChangeCompany(C);
        CA.ChangeCompany(C);
        Assert.IsTrue(Ch.IsEmpty(), 'no child rows in ' + LogMgt.Co(C));
        Assert.IsTrue(CK.IsEmpty(), 'no key child rows in ' + LogMgt.Co(C));
        Assert.IsTrue(CA.IsEmpty(), 'no arm rows in ' + LogMgt.Co(C));
    end;

    local procedure AssertSharedChild(Expected: Code[20])
    var
        CS: Record "WB7 Child Shared";
    begin
        Assert.AreEqual(1, CS.Count(), 'shared child rows');
        CS.FindFirst();
        Assert.AreEqual(Expected, CS.Ref, 'shared child reference');
    end;

    local procedure Cascade(Route: Text; Where: Text)
    begin
        Initialize();
        Parents('');
        Fill(Where);
        Commit();
        Assert.IsTrue(DoRename(Route, 'B'), 'Rename result');
    end;

    [Test]
    procedure Cascade_ChangeCompany_ChildrenOther()
    begin
        Cascade('cc', 'other');
        AssertParents(CompanyName(), 'A');
        AssertNoRelated(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertRelatedFollowed(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_ChangeCompany_ChildrenHome()
    begin
        Cascade('cc', 'home');
        AssertParents(CompanyName(), 'A');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertNoRelated(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_ChangeCompany_ChildrenBoth()
    begin
        Cascade('cc', 'both');
        AssertParents(CompanyName(), 'A');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertRelatedFollowed(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_RecordRefOpen_ChildrenOther()
    begin
        Cascade('rr', 'other');
        AssertParents(CompanyName(), 'A');
        AssertNoRelated(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertRelatedFollowed(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_RecordRefOpen_ChildrenHome()
    begin
        Cascade('rr', 'home');
        AssertParents(CompanyName(), 'A');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertNoRelated(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_RecordRefOpen_ChildrenBoth()
    begin
        Cascade('rr', 'both');
        AssertParents(CompanyName(), 'A');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertRelatedFollowed(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_OwnCompany_ChildrenOther()
    begin
        Cascade('own', 'other');
        AssertParents(CompanyName(), 'B');
        AssertNoRelated(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'A');
        AssertRelatedKept(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_OwnCompany_ChildrenHome()
    begin
        Cascade('own', 'home');
        AssertParents(CompanyName(), 'B');
        AssertRelatedFollowed(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'A');
        AssertNoRelated(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Cascade_OwnCompany_ChildrenBoth()
    begin
        Cascade('own', 'both');
        AssertParents(CompanyName(), 'B');
        AssertRelatedFollowed(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'A');
        AssertRelatedKept(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    // the references of the per-company rows of one company that relate to the shared parent
    local procedure SharedRefs(C: Text) T: Text
    var
        SC: Record "WB7 SChild";
    begin
        SC.ChangeCompany(C);
        if SC.FindSet() then
            repeat
                T += SC.Ref;
            until SC.Next() = 0;
    end;

    local procedure SharedParent(Route: Text; Where: Text)
    var
        PS: Record "WB7 Parent Shared";
        SC: Record "WB7 SChild";
        SS: Record "WB7 SChild Shared";
        R: RecordRef;
        K: FieldRef;
        C: Text;
    begin
        Initialize();
        PS."No." := 'A';
        PS.Insert();
        foreach C in Companies(Where) do begin
            SC.ChangeCompany(C);
            SC.E := 1;
            SC.Ref := 'A';
            SC.Insert();
        end;
        SS.E := 1;
        SS.Ref := 'A';
        SS.Insert();
        Commit();
        case Route of
            'cc':
                begin
                    Clear(PS);
                    PS.ChangeCompany(LogMgt.OtherCompany());
                    PS.Get('A');
                    PS.Rename('B');
                end;
            'plain':
                begin
                    PS.Get('A');
                    PS.Rename('B');
                end;
            'rr':
                begin
                    R.Open(Database::"WB7 Parent Shared", false, LogMgt.OtherCompany());
                    K := R.Field(1);
                    K.SetRange('A');
                    R.FindFirst();
                    R.Rename('B');
                end;
        end;
    end;

    local procedure AssertSharedParentRows(HomeRefs: Text; OtherRefs: Text)
    var
        SS: Record "WB7 SChild Shared";
    begin
        Assert.AreEqual(HomeRefs, SharedRefs(CompanyName()), 'rows of the session company');
        Assert.AreEqual(OtherRefs, SharedRefs(LogMgt.OtherCompany()), 'rows of the other company');
        SS.FindFirst();
        Assert.AreEqual('B', SS.Ref, 'shared child of the shared parent');
    end;

    [Test]
    procedure SharedParent_ChangeCompany_ChildrenBoth()
    begin
        SharedParent('cc', 'both');
        AssertSharedParentRows('B', 'B');
    end;

    [Test]
    procedure SharedParent_ChangeCompany_ChildrenHome()
    begin
        SharedParent('cc', 'home');
        AssertSharedParentRows('B', '');
    end;

    [Test]
    procedure SharedParent_ChangeCompany_ChildrenOther()
    begin
        SharedParent('cc', 'other');
        AssertSharedParentRows('', 'B');
    end;

    [Test]
    procedure SharedParent_Plain_ChildrenBoth()
    begin
        SharedParent('plain', 'both');
        AssertSharedParentRows('B', 'B');
    end;

    [Test]
    procedure SharedParent_Plain_ChildrenOther()
    begin
        SharedParent('plain', 'other');
        AssertSharedParentRows('', 'B');
    end;

    [Test]
    procedure SharedParent_Plain_ChildrenHome()
    begin
        SharedParent('plain', 'home');
        AssertSharedParentRows('B', '');
    end;

    [Test]
    procedure SharedParent_RecordRefOpen_ChildrenBoth()
    begin
        SharedParent('rr', 'both');
        AssertSharedParentRows('B', 'B');
    end;

    local procedure Triggers(Route: Text)
    begin
        Initialize();
        Parents('');
        Fill('both');
        Commit();
        DoRename(Route, 'B');
    end;

    // the log row at this position, in the order the triggers and events wrote it
    local procedure AssertLog(Position: Integer; Expected: Text)
    var
        Lg: Record "WB7 Log";
        i: Integer;
    begin
        Lg.FindSet();
        for i := 2 to Position do
            Lg.Next();
        Assert.AreEqual(Expected, Lg.T, 'log row ' + Format(Position));
    end;

    local procedure AssertLogCount(Expected: Integer)
    var
        Lg: Record "WB7 Log";
    begin
        Assert.AreEqual(Expected, Lg.Count(), 'log rows');
    end;

    local procedure AssertSideRows(Home: Integer; Other: Integer)
    var
        Side: Record "WB7 Side";
        SideX: Record "WB7 Side";
    begin
        SideX.ChangeCompany(LogMgt.OtherCompany());
        Assert.AreEqual(Home, Side.Count(), 'rows the trigger wrote in the session company');
        Assert.AreEqual(Other, SideX.Count(), 'rows the trigger wrote in the other company');
    end;

    // Rename of the parent in the other company: cur=x, and the related rows of the other company (cx) change
    local procedure AssertSwitchedTriggerLog()
    begin
        AssertLogCount(10);
        AssertLog(1, 'ev before rt=true co=h cur=x A>B ch=A cx=A');
        AssertLog(2, 'ext before co=h cur=x A>B ch=A cx=A');
        AssertLog(3, 'OnRename co=h cur=x A>B ch=A cx=A');
        AssertLog(4, 'own get old=true name= sidebefore=0');
        AssertLog(5, 'ext after co=h cur=x A>B ch=A cx=A');
        AssertLog(6, 'stored old=false new=true');
        AssertLog(7, 'child ev modify rt=false co=h cur=x B>B ch=A cx=B');
        AssertLog(8, 'child ev modify rt=false co=h cur=x B>B ch=A cx=B');
        AssertLog(9, 'childkey ev rename rt=false co=h cur=x A>B ch=A cx=B');
        AssertLog(10, 'ev after rt=true co=h cur=x A>B ch=A cx=B');
        AssertSideRows(1, 0);
        AssertParents(CompanyName(), 'A');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertRelatedFollowed(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Triggers_ChangeCompany()
    begin
        Triggers('cc');
        AssertSwitchedTriggerLog();
    end;

    [Test]
    procedure Triggers_RecordRefOpen()
    begin
        Triggers('rr');
        AssertSwitchedTriggerLog();
    end;

    [Test]
    procedure Triggers_OwnCompany()
    begin
        Triggers('own');
        AssertLogCount(10);
        AssertLog(1, 'ev before rt=true co=h cur=h A>B ch=A cx=A');
        AssertLog(2, 'ext before co=h cur=h A>B ch=A cx=A');
        AssertLog(3, 'OnRename co=h cur=h A>B ch=A cx=A');
        AssertLog(4, 'own get old=true name= sidebefore=0');
        AssertLog(5, 'ext after co=h cur=h A>B ch=A cx=A');
        AssertLog(6, 'stored old=false new=true');
        AssertLog(7, 'child ev modify rt=false co=h cur=h B>B ch=B cx=A');
        AssertLog(8, 'child ev modify rt=false co=h cur=h B>B ch=B cx=A');
        AssertLog(9, 'childkey ev rename rt=false co=h cur=h A>B ch=B cx=A');
        AssertLog(10, 'ev after rt=true co=h cur=h A>B ch=B cx=A');
        AssertSideRows(1, 0);
        AssertParents(CompanyName(), 'B');
        AssertRelatedFollowed(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'A');
        AssertRelatedKept(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    [Test]
    procedure Triggers_SharedParent_ChangeCompany()
    var
        PS: Record "WB7 Parent Shared";
    begin
        Initialize();
        PS."No." := 'A';
        PS.Insert();
        Commit();
        PS.ChangeCompany(LogMgt.OtherCompany());
        PS.Rename('B');
        AssertLogCount(1);
        AssertLog(1, 'OnRename shared co=h cur=x A>B ch= cx=');
        AssertSideRows(0, 0);
    end;

    local procedure Failing(Route: Text; Stage: Text[30])
    begin
        Initialize();
        Parents(Stage);
        Fill('both');
        Commit();
        asserterror DoRename(Route, 'B');
    end;

    local procedure AssertNothingRenamed(ExpectedError: Text)
    begin
        Assert.AreEqual(ExpectedError, GetLastErrorText(), 'error text');
        AssertLogCount(0);
        AssertSideRows(0, 0);
        AssertParents(CompanyName(), 'A');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'A');
        AssertRelatedKept(LogMgt.OtherCompany());
        AssertSharedChild('A');
    end;

    [Test]
    procedure Error_OnBeforeEvent_ChangeCompany()
    begin
        Failing('cc', 'ERRB');
        AssertNothingRenamed('WB7 fail ERRB');
    end;

    [Test]
    procedure Error_OnRename_ChangeCompany()
    begin
        Failing('cc', 'ERRT');
        AssertNothingRenamed('WB7 fail ERRT');
    end;

    [Test]
    procedure Error_ExtOnAfterRename_ChangeCompany()
    begin
        Failing('cc', 'ERRX');
        AssertNothingRenamed('WB7 fail ERRX');
    end;

    [Test]
    procedure Error_OnAfterEvent_ChangeCompany()
    begin
        Failing('cc', 'ERRA');
        AssertNothingRenamed('WB7 fail ERRA');
    end;

    [Test]
    procedure Error_OnAfterEvent_RecordRefOpen()
    begin
        Failing('rr', 'ERRA');
        AssertNothingRenamed('WB7 fail ERRA');
    end;

    [Test]
    procedure Error_OnAfterEvent_OwnCompany()
    begin
        Failing('own', 'ERRA');
        AssertNothingRenamed('WB7 fail ERRA');
    end;

    // the company of the renamed record ('own': the session company) already has the target key 'B'
    local procedure TargetExists(Route: Text)
    var
        Done: Boolean;
    begin
        Initialize();
        Parent(CompanyName(), 'A', '');
        Parent(LogMgt.OtherCompany(), 'A', '');
        if Route = 'own' then
            Parent(CompanyName(), 'B', '')
        else
            Parent(LogMgt.OtherCompany(), 'B', '');
        Fill('both');
        Commit();
        asserterror Done := DoRename(Route, 'B');
    end;

    local procedure AssertBlocked(ExpectedError: Text; ExpectedCode: Text; HomeParents: Text; OtherParents: Text)
    begin
        Assert.AreEqual(ExpectedError, GetLastErrorText(), 'error text');
        Assert.AreEqual(ExpectedCode, GetLastErrorCode(), 'error code');
        AssertParents(CompanyName(), HomeParents);
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), OtherParents);
        AssertRelatedKept(LogMgt.OtherCompany());
        AssertSharedChild('A');
    end;

    [Test]
    procedure TargetExists_ChangeCompany()
    begin
        TargetExists('cc');
        AssertBlocked('The record in table WB7 Parent already exists. Identification fields and values: No.=''B''', 'DB:RecordExists', 'A', 'AB');
    end;

    [Test]
    procedure TargetExists_RecordRefOpen()
    begin
        TargetExists('rr');
        AssertBlocked('The record in table WB7 Parent already exists. Identification fields and values: No.=''B''', 'DB:RecordExists', 'A', 'AB');
    end;

    [Test]
    procedure TargetExists_OwnCompany()
    begin
        TargetExists('own');
        AssertBlocked('The record in table WB7 Parent already exists. Identification fields and values: No.=''B''', 'DB:RecordExists', 'AB', 'A');
    end;

    [Test]
    procedure NoRowInOther_ChangeCompany()
    var
        P: Record "WB7 Parent";
    begin
        Initialize();
        Parent(CompanyName(), 'A', '');
        Fill('both');
        Commit();
        P.Get('A');
        P.ChangeCompany(LogMgt.OtherCompany());
        asserterror P.Rename('B');
        AssertBlocked('The WB7 Parent does not exist. Identification fields and values: No.=''A''', 'DB:RecordNotFound', 'A', '');
    end;

    [Test]
    procedure TargetExistsHomeOnly_ChangeCompany()
    begin
        Initialize();
        Parents('');
        Parent(CompanyName(), 'B', '');
        Fill('both');
        Commit();
        Assert.IsTrue(DoRename('cc', 'B'), 'Rename result');
        AssertParents(CompanyName(), 'AB');
        AssertRelatedKept(CompanyName());
        AssertParents(LogMgt.OtherCompany(), 'B');
        AssertRelatedFollowed(LogMgt.OtherCompany());
        AssertSharedChild('B');
    end;

    local procedure Link(RecId: RecordId; Tag: Text; C: Text)
    var
        L: Record "Record Link";
    begin
        L.Init();
        L."Record ID" := RecId;
        L.URL1 := 'wb7:' + Tag;
        L.Company := CopyStr(C, 1, 30);
        L.Insert(true);
    end;

    local procedure RidKey(RecId: RecordId) Rid: Text
    begin
        Rid := Format(RecId);
        Rid := CopyStr(Rid, StrPos(Rid, ':') + 2);
    end;

    // the link with this tag hangs on the row with this key and keeps this Company value
    local procedure AssertLink(Tag: Text; ExpectedKey: Text; ExpectedCompany: Text)
    var
        L: Record "Record Link";
    begin
        L.SetRange(URL1, 'wb7:' + Tag);
        Assert.AreEqual(1, L.Count(), 'links with tag ' + Tag);
        L.FindFirst();
        Assert.AreEqual(ExpectedKey, RidKey(L."Record ID"), 'row of link ' + Tag);
        Assert.AreEqual(ExpectedCompany, L.Company, 'company of link ' + Tag);
    end;

    local procedure AssertLinkCount(Expected: Integer)
    var
        L: Record "Record Link";
    begin
        L.SetFilter(URL1, 'wb7:*');
        Assert.AreEqual(Expected, L.Count(), 'links');
    end;

    // one link per company on the parent (p), the key child (ck) and the plain child (ch); h and x name the company
    local procedure Links(Route: Text)
    var
        P: Record "WB7 Parent";
        CK: Record "WB7 Child Key";
        Ch: Record "WB7 Child";
        C: Text;
    begin
        Initialize();
        Parents('');
        Fill('both');
        foreach C in Companies('both') do begin
            P.ChangeCompany(C);
            P.Get('A');
            Link(P.RecordId(), 'p' + LogMgt.Co(C), C);
            CK.ChangeCompany(C);
            CK.FindFirst();
            Link(CK.RecordId(), 'ck' + LogMgt.Co(C), C);
            Ch.ChangeCompany(C);
            Ch.FindFirst();
            Link(Ch.RecordId(), 'ch' + LogMgt.Co(C), C);
        end;
        Commit();
        DoRename(Route, 'B');
    end;

    local procedure AssertSwitchedLinks()
    begin
        AssertLinkCount(6);
        AssertLink('ph', 'A', CompanyName());
        AssertLink('ckh', 'A,1', CompanyName());
        AssertLink('chh', '1', CompanyName());
        AssertLink('px', 'B', LogMgt.OtherCompany());
        AssertLink('ckx', 'B,1', LogMgt.OtherCompany());
        AssertLink('chx', '1', LogMgt.OtherCompany());
    end;

    [Test]
    procedure Links_ParentAndChild_ChangeCompany()
    begin
        Links('cc');
        AssertSwitchedLinks();
    end;

    [Test]
    procedure Links_ParentAndChild_RecordRefOpen()
    begin
        Links('rr');
        AssertSwitchedLinks();
    end;

    [Test]
    procedure Links_ParentAndChild_OwnCompany()
    begin
        Links('own');
        AssertLinkCount(6);
        AssertLink('ph', 'B', CompanyName());
        AssertLink('ckh', 'B,1', CompanyName());
        AssertLink('chh', '1', CompanyName());
        AssertLink('px', 'A', LogMgt.OtherCompany());
        AssertLink('ckx', 'A,1', LogMgt.OtherCompany());
        AssertLink('chx', '1', LogMgt.OtherCompany());
    end;

    // on one row, a link of each Company value: tag + h (session company), x (the other company), b (blank)
    local procedure ThreeLinks(RecId: RecordId; Tag: Text)
    begin
        Link(RecId, Tag + 'h', CompanyName());
        Link(RecId, Tag + 'x', LogMgt.OtherCompany());
        Link(RecId, Tag + 'b', '');
    end;

    local procedure AssertThreeLinks(Tag: Text; HomeKey: Text; OtherKey: Text; BlankKey: Text)
    begin
        AssertLink(Tag + 'h', HomeKey, CompanyName());
        AssertLink(Tag + 'x', OtherKey, LogMgt.OtherCompany());
        AssertLink(Tag + 'b', BlankKey, '');
    end;

    // links on a per-company child row of each company (ckh, ckx) and on a shared child row (sk)
    local procedure ChildLinks(Route: Text)
    var
        CK: Record "WB7 Child Key";
        CSK: Record "WB7 Child Shared Key";
        C: Text;
    begin
        Initialize();
        Parents('');
        foreach C in Companies('both') do begin
            CK.ChangeCompany(C);
            CK.Ref := 'A';
            CK.Line := 1;
            CK.Insert();
            ThreeLinks(CK.RecordId(), 'ck' + LogMgt.Co(C));
        end;
        CSK.Ref := 'A';
        CSK.Line := 1;
        CSK.Insert();
        ThreeLinks(CSK.RecordId(), 'sk');
        Commit();
        DoRename(Route, 'B');
    end;

    local procedure AssertSwitchedChildLinks()
    begin
        AssertLinkCount(9);
        AssertThreeLinks('ckh', 'A,1', 'B,1', 'A,1');
        AssertThreeLinks('ckx', 'A,1', 'B,1', 'A,1');
        AssertThreeLinks('sk', 'B,1', 'B,1', 'B,1');
    end;

    [Test]
    procedure ChildRowLinks_ChangeCompany()
    begin
        ChildLinks('cc');
        AssertSwitchedChildLinks();
    end;

    [Test]
    procedure ChildRowLinks_RecordRefOpen()
    begin
        ChildLinks('rr');
        AssertSwitchedChildLinks();
    end;

    [Test]
    procedure ChildRowLinks_OwnCompany()
    begin
        ChildLinks('own');
        AssertLinkCount(9);
        AssertThreeLinks('ckh', 'B,1', 'A,1', 'A,1');
        AssertThreeLinks('ckx', 'B,1', 'A,1', 'A,1');
        AssertThreeLinks('sk', 'B,1', 'B,1', 'B,1');
    end;

    local procedure SharedParentKeyChild(Switched: Boolean)
    var
        PS: Record "WB7 Parent Shared";
        SK: Record "WB7 SChild Key";
        C: Text;
    begin
        Initialize();
        PS."No." := 'A';
        PS.Insert();
        foreach C in Companies('both') do begin
            SK.ChangeCompany(C);
            SK.Ref := 'A';
            SK.Line := 1;
            SK.Insert();
            ThreeLinks(SK.RecordId(), 'sk' + LogMgt.Co(C));
        end;
        Commit();
        if Switched then
            PS.ChangeCompany(LogMgt.OtherCompany());
        PS.Get('A');
        PS.Rename('B');
    end;

    local procedure AssertSharedParentKeyChild()
    var
        SK: Record "WB7 SChild Key";
        C: Text;
    begin
        foreach C in Companies('both') do begin
            SK.ChangeCompany(C);
            Assert.AreEqual(1, SK.Count(), 'key child rows in ' + LogMgt.Co(C));
            SK.FindFirst();
            Assert.AreEqual('B,1', RidKey(SK.RecordId()), 'key child row in ' + LogMgt.Co(C));
        end;
        AssertLinkCount(6);
        AssertThreeLinks('skh', 'B,1', 'B,1', 'A,1');
        AssertThreeLinks('skx', 'B,1', 'B,1', 'A,1');
    end;

    [Test]
    procedure SharedParentKeyChild_ChangeCompany()
    begin
        SharedParentKeyChild(true);
        AssertSharedParentKeyChild();
    end;

    [Test]
    procedure SharedParentKeyChild_Plain()
    begin
        SharedParentKeyChild(false);
        AssertSharedParentKeyChild();
    end;

    local procedure ExtAfter(Route: Text)
    var
        P: Record "WB7 Parent";
        Lg: Record "WB7 Log";
        C: Text;
    begin
        Initialize();
        Parents('');
        C := LogMgt.OtherCompany();
        if Route = 'own' then
            C := CompanyName();
        P.ChangeCompany(C);
        P.Get('A');
        Link(P.RecordId(), 'p', C);
        Commit();
        DoRename(Route, 'B');
        Lg.SetFilter(T, 'stored*');
        Lg.FindFirst();
        Assert.AreEqual('stored old=false new=true link=WB7 Parent: B', Lg.T, 'rows and link inside the extension OnAfterRename');
    end;

    [Test]
    procedure ExtOnAfterRename_Stored_ChangeCompany()
    begin
        ExtAfter('cc');
    end;

    [Test]
    procedure ExtOnAfterRename_Stored_OwnCompany()
    begin
        ExtAfter('own');
    end;

    // Blob_*: the Blob fields of Rec and xRec of a related row. Without CalcFields both are a record read from the
    // database: Length is the stored size (15 for 'installed'), a stream reads empty. A write to one does not show in the
    // other and none is stored. Observed with a standalone app, 12 tests, content hash ac7bae8e002c, BC 28.5.
    local procedure RunBlobCascade(Mode: Integer; InKey: Boolean; RecSeen: Text; XRecSeen: Text)
    var
        P: Record "WB7 Blob Parent";
        C: Record "WB7 Blob Child";
        K: Record "WB7 Blob Child Key";
        L: Record "WB7 Log";
        O: OutStream;
        I: InStream;
        T: Text;
    begin
        Initialize();
        P.ChangeCompany(LogMgt.OtherCompany());
        C.ChangeCompany(LogMgt.OtherCompany());
        K.ChangeCompany(LogMgt.OtherCompany());
        P.DeleteAll();
        C.DeleteAll();
        K.DeleteAll();
        L.DeleteAll();
        P.Code := 'A';
        P.Insert();
        if InKey then begin
            K.Parent := 'A';
            K.Id := 1;
            K.Mode := Mode;
            K.Content.CreateOutStream(O);
            O.WriteText('installed');
            K.Insert();
        end else begin
            C.Id := 1;
            C.Parent := 'A';
            C.Mode := Mode;
            C.Content.CreateOutStream(O);
            O.WriteText('installed');
            C.Insert();
        end;
        Commit();
        P.Get('A');
        P.Rename('B');
        L.FindSet();
        Assert.AreEqual(RecSeen, L.T, 'Rec');
        L.Next();
        Assert.AreEqual(XRecSeen, L.T, 'xRec');
        if InKey then begin
            K.Get('B', 1);
            K.CalcFields(Content);
            K.Content.CreateInStream(I);
        end else begin
            C.Get(1);
            C.CalcFields(Content);
            C.Content.CreateInStream(I);
        end;
        I.ReadText(T);
        Assert.AreEqual('installed', T, 'stored content');
    end;

    [Test]
    procedure Blob_Modify_Read()
    begin
        RunBlobCascade(0, false, 'rec hv=true len=15 t=', 'xrec hv=true len=15 t=');
    end;

    [Test]
    procedure Blob_Modify_CalcFields_Read()
    begin
        RunBlobCascade(5, false, 'rec hv=true len=9 t=installed', 'xrec hv=true len=9 t=installed');
    end;

    [Test]
    procedure Blob_Modify_WriteXRec()
    begin
        RunBlobCascade(1, false, 'rec hv=true len=15 t=', 'xrec hv=true len=2 t=xx');
    end;

    [Test]
    procedure Blob_Modify_CalcFields_WriteXRec()
    begin
        RunBlobCascade(2, false, 'rec hv=true len=9 t=installed', 'xrec hv=true len=9 t=xxstalled');
    end;

    [Test]
    procedure Blob_Modify_WriteRec()
    begin
        RunBlobCascade(3, false, 'rec hv=true len=2 t=xx', 'xrec hv=true len=15 t=');
    end;

    [Test]
    procedure Blob_Modify_CalcFields_WriteRec()
    begin
        RunBlobCascade(4, false, 'rec hv=true len=9 t=xxstalled', 'xrec hv=true len=9 t=installed');
    end;

    [Test]
    procedure Blob_Rename_Read()
    begin
        RunBlobCascade(0, true, 'rec hv=true len=15 t=', 'xrec hv=true len=15 t=');
    end;

    [Test]
    procedure Blob_Rename_CalcFields_Read()
    begin
        RunBlobCascade(5, true, 'rec hv=true len=9 t=installed', 'xrec hv=false len=0 t=');
    end;

    [Test]
    procedure Blob_Rename_WriteXRec()
    begin
        RunBlobCascade(1, true, 'rec hv=true len=15 t=', 'xrec hv=true len=2 t=xx');
    end;

    [Test]
    procedure Blob_Rename_CalcFields_WriteXRec()
    begin
        RunBlobCascade(2, true, 'rec hv=true len=9 t=installed', 'xrec hv=true len=2 t=xx');
    end;

    [Test]
    procedure Blob_Rename_WriteRec()
    begin
        RunBlobCascade(3, true, 'rec hv=true len=2 t=xx', 'xrec hv=true len=15 t=');
    end;

    [Test]
    procedure Blob_Rename_CalcFields_WriteRec()
    begin
        RunBlobCascade(4, true, 'rec hv=true len=9 t=xxstalled', 'xrec hv=false len=0 t=');
    end;

    [Test]
    procedure Zz_DeleteTheOtherCompany()
    var
        Company: Record Company;
    begin
        DeleteRows(CompanyName());
        DeleteRows(LogMgt.OtherCompany());
        if Company.Get(LogMgt.OtherCompany()) then
            Company.Delete();
        Commit();
        Assert.IsFalse(Company.Get(LogMgt.OtherCompany()), 'the other company row is gone');
    end;
}
