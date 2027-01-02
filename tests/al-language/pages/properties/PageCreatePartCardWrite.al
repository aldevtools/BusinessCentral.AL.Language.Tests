// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/properties/devenv-runpagemode-property
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the tables and pages are the facts the cells flip.
// Probe (al-runner 12785): a value typed into a field of a CardPart FactBox. The host is a Document page opened with
//   RunPageMode = Create whose OnNewRecord sets the linked field (a Code[10] link); the part's table holds a row of the
//   blank key and a row of that value. Flipped: a read of the part before the write, a second write, a host field typed
//   first, the host key typed first (alone or with a host field, also without the blank row), and a stored host opened
//   with OpenEdit. Each test asserts the part's rows and the stored hosts.
//   In every cell the part's row keeps its value after Close(); the new host is stored.
// Not measured: a ListPart; a link on a non-text key; a part write kept by another means than Close().
// Measured on 28.5.

table 90032 "RPM CW Row"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; Name; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

table 90033 "RPM CW Doc"
{
    DataClassification = SystemMetadata;
    fields { field(1; "No."; Code[10]) { } field(2; "Sell-to No."; Code[10]) { } field(3; Memo; Code[10]) { } }
    keys { key(PK; "No.") { Clustered = true; } }
}

page 90033 "RPM CW Fact"
{
    PageType = CardPart;
    SourceTable = "RPM CW Row";
    ApplicationArea = All;

    layout { area(Content) { field(Plain; Rec.Name) { } } }
}

page 90034 "RPM CW Card"
{
    PageType = Document;
    SourceTable = "RPM CW Doc";
    ApplicationArea = All;

    layout
    {
        area(Content)
        {
            field("No."; Rec."No.") { }
            field(Memo; Rec.Memo) { }
        }
        area(FactBoxes) { part(Info; "RPM CW Fact") { SubPageLink = "No." = field("Sell-to No."); } }
    }

    trigger OnNewRecord(BelowxRec: Boolean) begin Rec."Sell-to No." := 'H2'; end;
}

page 90035 "RPM CW Launcher"
{
    PageType = Card;
    SourceTable = "RPM CW Row";
    ApplicationArea = All;

    layout { area(Content) { field("No."; Rec."No.") { } } }
    actions
    {
        area(Processing)
        {
            action(NewDoc) { RunObject = page "RPM CW Card"; RunPageMode = Create; }
        }
    }
}

codeunit 96158 "RPM Create Part Card Write"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

    local procedure Open(var P: TestPage "RPM CW Card")
    var
        R: Record "RPM CW Row";
        D: Record "RPM CW Doc";
        Launch: TestPage "RPM CW Launcher";
    begin
        D.DeleteAll();
        R.DeleteAll();
        R."No." := '';
        R.Name := 'B';
        R.Insert();
        R."No." := 'H2';
        R.Name := 'H';
        R.Insert();
        Commit();
        Launch.OpenView();
        P.Trap();
        Launch.NewDoc.Invoke();
    end;

    local procedure State(): Text
    var
        R: Record "RPM CW Row";
        D: Record "RPM CW Doc";
        T: Text;
    begin
        if R.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2]', R."No.", R.Name);
            until R.Next() = 0;
        T += ' hosts ';
        if D.FindSet() then
            repeat
                T += StrSubstNo('[%1,%2]', D."No.", D."Sell-to No.");
            until D.Next() = 0;
        exit(T);
    end;

    [Test]
    procedure ReadWriteClose()
    var
        P: TestPage "RPM CW Card";
    begin
        Open(P);
        Assert.AreEqual('H', P.Info.Plain.Value, 'shown row');
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [,H2]', State(), 'rows');
    end;

    [Test]
    procedure WriteClose()
    var
        P: TestPage "RPM CW Card";
    begin
        Open(P);
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [,H2]', State(), 'rows');
    end;

    [Test]
    procedure WriteReadBack()
    var
        P: TestPage "RPM CW Card";
    begin
        Open(P);
        P.Info.Plain.SetValue('N1');
        Assert.AreEqual('[,B][H2,H] hosts [,H2]', State(), 'after the first write');
        Assert.AreEqual('N1', P.Info.Plain.Value, 'read back');
        P.Info.Plain.SetValue('N2');
        Assert.AreEqual('[,B][H2,H] hosts [,H2]', State(), 'after the second write');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [,H2]', State(), 'closed');
    end;

    [Test]
    procedure HostFirstThenWrite()
    var
        P: TestPage "RPM CW Card";
    begin
        Open(P);
        P.Memo.SetValue('M1');
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [,H2]', State(), 'rows');
    end;

    [Test]
    procedure HostKeyAndFieldThenWrite()
    var
        P: TestPage "RPM CW Card";
    begin
        Open(P);
        P."No.".SetValue('A1');
        P.Memo.SetValue('M1');
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [A1,H2]', State(), 'rows');
    end;

    [Test]
    procedure HostKeyThenWrite()
    var
        P: TestPage "RPM CW Card";
    begin
        Open(P);
        P."No.".SetValue('A1');
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [A1,H2]', State(), 'rows');
    end;

    [Test]
    procedure HostKeyAndFieldNoBlankRow()
    var
        P: TestPage "RPM CW Card";
        R: Record "RPM CW Row";
        Launch: TestPage "RPM CW Launcher";
    begin
        Open(P);
        P.Close();
        R.Get('');
        R.Delete();
        Commit();
        Launch.OpenView();
        P.Trap();
        Launch.NewDoc.Invoke();
        P."No.".SetValue('A1');
        P.Memo.SetValue('M1');
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[H2,H] hosts [A1,H2]', State(), 'rows');
    end;

    [Test]
    procedure StoredHostControl()
    var
        P: TestPage "RPM CW Card";
        D: Record "RPM CW Doc";
    begin
        Open(P);
        P.Close();
        D.DeleteAll();
        D."No." := 'D1';
        D."Sell-to No." := 'H2';
        D.Insert();
        Commit();
        P.OpenEdit();
        P.Info.Plain.SetValue('N1');
        P.Close();
        Assert.AreEqual('[,B][H2,H] hosts [D1,H2]', State(), 'rows');
    end;
}
