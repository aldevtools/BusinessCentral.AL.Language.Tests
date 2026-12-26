// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/system/system-clearall-method
// Scope: in-scope
// Fixtures used: "CKK Row" (table 86270), "CNC Holder Real" (86910), "CNP Spy" (88416); own codeunits 76032, 76033 and tables 76037, 76038
// Probe: the library path of "CNP Path Test" (88422) with other kinds of calls between the [Test] method and the procedure
// that holds "CNC Holder Real" in a local variable: handler functions, one and many table procedures on one and two tables, a
// table local procedure, another codeunit, an internal procedure, a [TryFunction] and a [CommitBehavior] procedure. The
// cells are FrameKind_* in "CNP Path Test". al-runner issue 10622.
// local object: the calls under test are those of these objects themselves.
// BC versions: 27, 28, 29
codeunit 76032 "CNP Frame Lib"
{
    var
        Holder: Codeunit "CNC Holder Real";

    procedure PostPick(var Row: Record "CKK Row")
    var
        Posting: Codeunit "CNC Holder Real";
        Spy: Codeunit "CNP Spy";
        Success: Boolean;
    begin
        Clear(Posting);
        Posting.SetMode(1, false);
        Commit();
        Success := Posting.Run(Row);
        Spy.Put('result', Format(Success, 0, 9));
        Spy.Put('owner', Posting.OwnerState());
        Spy.Put('end', Posting.EndState());
        Spy.Put('after', Posting.State());
        Clear(Posting);
        Spy.Put('cleared', Posting.State());
    end;

    procedure ViaInternal(var Row: Record "CKK Row")
    begin
        Inner(Row);
    end;

    internal procedure Inner(var Row: Record "CKK Row")
    begin
        PostPick(Row);
    end;

    procedure MessageThenHandler()
    begin
        Message('go');
    end;

    procedure ConfirmThenHandler()
    begin
        if not Confirm('go', false) then
            Error('not confirmed');
    end;

    procedure MessageThenPost(var Row: Record "CKK Row")
    begin
        Message('note');
        PostPick(Row);
    end;

    procedure ConfirmThenPost(var Row: Record "CKK Row")
    begin
        if Confirm('note', false) then
            PostPick(Row);
    end;

    procedure ViaTry(var Row: Record "CKK Row")
    begin
        if not TryPost(Row) then
            Error(GetLastErrorText());
    end;

    [TryFunction]
    local procedure TryPost(var Row: Record "CKK Row")
    begin
        PostWithoutCommit(Row);
    end;

    procedure ViaCommitIgnore(var Row: Record "CKK Row")
    begin
        IgnoreHop(Row);
    end;

    [CommitBehavior(CommitBehavior::Ignore)]
    local procedure IgnoreHop(var Row: Record "CKK Row")
    begin
        PostPick(Row);
    end;

    procedure ViaCommitError(var Row: Record "CKK Row")
    begin
        ErrorHop(Row);
    end;

    [CommitBehavior(CommitBehavior::Error)]
    local procedure ErrorHop(var Row: Record "CKK Row")
    begin
        PostWithoutCommit(Row);
    end;

    local procedure PostWithoutCommit(var Row: Record "CKK Row")
    var
        Posting: Codeunit "CNC Holder Real";
        Spy: Codeunit "CNP Spy";
        Success: Boolean;
    begin
        Clear(Posting);
        Posting.SetMode(1, false);
        Success := Posting.Run(Row);
        Spy.Put('result', Format(Success, 0, 9));
        Spy.Put('owner', Posting.OwnerState());
        Spy.Put('end', Posting.EndState());
        Spy.Put('after', Posting.State());
        Clear(Posting);
        Spy.Put('cleared', Posting.State());
    end;
}

table 76037 "CNP Frame First"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    procedure Many(var Row: Record "CKK Row")
    begin
        Three(Row);
    end;

    procedure Three(var Row: Record "CKK Row")
    begin
        Two(Row);
    end;

    procedure Two(var Row: Record "CKK Row")
    begin
        One(Row);
    end;

    procedure One(var Row: Record "CKK Row")
    var
        Lib: Codeunit "CNP Frame Lib";
    begin
        Lib.PostPick(Row);
    end;

    procedure ToSecond(var Row: Record "CKK Row")
    var
        Second: Record "CNP Frame Second";
    begin
        Second.One(Row);
    end;

    procedure Alternate(var Row: Record "CKK Row")
    var
        Second: Record "CNP Frame Second";
    begin
        Second.Back(Row);
    end;

    procedure ThroughLocal(var Row: Record "CKK Row")
    begin
        LocalPost(Row);
    end;

    local procedure LocalPost(var Row: Record "CKK Row")
    var
        Lib: Codeunit "CNP Frame Lib";
    begin
        Lib.PostPick(Row);
    end;

    procedure ThroughLibrary(var Row: Record "CKK Row")
    var
        Mid: Codeunit "CNP Frame Mid";
    begin
        Mid.ToSecond(Row);
    end;
}

table 76038 "CNP Frame Second"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Integer) { }
    }
    keys
    {
        key(PK; "No.") { Clustered = true; }
    }

    procedure One(var Row: Record "CKK Row")
    var
        Lib: Codeunit "CNP Frame Lib";
    begin
        Lib.PostPick(Row);
    end;

    procedure Back(var Row: Record "CKK Row")
    var
        First: Record "CNP Frame First";
    begin
        First.ToSecond(Row);
    end;
}

codeunit 76033 "CNP Frame Mid"
{
    procedure ToLibrary(var Row: Record "CKK Row")
    var
        Lib: Codeunit "CNP Frame Lib";
    begin
        Lib.PostPick(Row);
    end;

    procedure ToSecond(var Row: Record "CKK Row")
    begin
        Hop(Row);
    end;

    local procedure Hop(var Row: Record "CKK Row")
    var
        Second: Record "CNP Frame Second";
    begin
        Second.One(Row);
    end;
}
