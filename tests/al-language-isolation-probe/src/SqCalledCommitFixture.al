namespace ALLanguage.IsolationProbe;

// Fixtures of the called-Commit cells of SqCalledCommit.al (AL Runner issue 9473): the Commit() that ends the insert's
// transaction runs in a procedure the test calls, not in the test body. Shapes only; no Microsoft code.
// - "LT SQC Committer": a Commit() in a method of another codeunit, in a local procedure of that codeunit, and in its
//   OnRun (reached by an unguarded Codeunit.Run).
// - "LT SQC Library": a library-like codeunit whose methods run the posting codeunit with an unguarded Codeunit.Run,
//   by id or through a codeunit variable.
// - "LT SQC Poster": a posting-like codeunit (TableNo on "LT SQM Row"): Commit(), the helper takes a number and inserts
//   an entry, the row write, Commit() in a local procedure two calls below OnRun, a second row write.
// - "LT SQC Releaser", "LT SQC Doc Poster", "LT SQC Receipt Poster": an insert inside a nested unguarded Run with the
//   Commit() in OnRun; a poster under a guarded Run inside an unguarded Run; a guarded Run with no Commit() inside.
// The record passed to the poster carries the sequence name in Description and the row key in Key; it is not inserted.
// No SingleInstance codeunit: every cell codeunit asserts its own readings.

codeunit 79586 "LT SQC Committer"
{
    trigger OnRun()
    begin
        CommitInLocal();
    end;

    procedure CommitNow()
    begin
        Commit();
    end;

    // The helper takes a number and inserts an entry, Record insert RowKey, Commit().
    procedure InsertAndCommit(Name: Text; CellCode: Code[10]; RowKey: Code[30])
    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
    begin
        Seq.InsertEntry(Name, CellCode);
        Access.InsertRow(RowKey);
        CommitInLocal();
    end;

    local procedure CommitInLocal()
    begin
        Commit();
    end;
}

codeunit 79587 "LT SQC Library"
{
    procedure PostById(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQM Row";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Codeunit.Run(Codeunit::"LT SQC Poster", Row);
    end;

    procedure PostByVariable(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQM Row";
        Poster: Codeunit "LT SQC Poster";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Poster.Run(Row);
    end;

    procedure CommitById()
    begin
        Codeunit.Run(Codeunit::"LT SQC Committer");
    end;

    // Commit(), then the poster with a guarded Codeunit.Run by id; the result is not read further.
    procedure PostGuarded(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQM Row";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Commit();
        if Codeunit.Run(Codeunit::"LT SQC Poster", Row) then;
    end;

    // Commit(), then the releaser (insert and row write, no Commit()) with a guarded Codeunit.Run by id.
    procedure ReleaseGuarded(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQM Row";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        Commit();
        if Codeunit.Run(Codeunit::"LT SQC Releaser", Row) then;
    end;

    procedure PostDocument(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQM Row";
        DocPoster: Codeunit "LT SQC Doc Poster";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        DocPoster.Run(Row);
    end;

    procedure PostReceipt(Name: Text; RowKey: Code[30])
    var
        Row: Record "LT SQM Row";
        ReceiptPoster: Codeunit "LT SQC Receipt Poster";
    begin
        Row."Key" := RowKey;
        Row.Description := CopyStr(Name, 1, MaxStrLen(Row.Description));
        ReceiptPoster.Run(Row);
    end;
}

codeunit 79588 "LT SQC Poster"
{
    TableNo = "LT SQM Row";

    trigger OnRun()
    begin
        Code(Rec);
    end;

    var
        SuppressCommit: Boolean;

    local procedure Code(Row: Record "LT SQM Row")
    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
    begin
        if not SuppressCommit then
            Commit();
        Seq.InsertEntry(Row.Description, CopyStr(Row.Description, 6, 2));
        Access.InsertRow(Row."Key");
        Finish();
        Access.InsertRow(CopyStr(Row."Key" + 'X', 1, 30));
    end;

    local procedure Finish()
    begin
        FinishPosting();
    end;

    local procedure FinishPosting()
    begin
        if not SuppressCommit then
            Commit();
    end;
}

// The helper takes a number and inserts an entry, Record insert Key; no Commit().
codeunit 79589 "LT SQC Releaser"
{
    TableNo = "LT SQM Row";

    trigger OnRun()
    var
        Seq: Codeunit "LT SQM Seq";
        Access: Codeunit "LT SQM Access";
    begin
        Seq.InsertEntry(Rec.Description, CopyStr(Rec.Description, 6, 2));
        Access.InsertRow(Rec."Key");
    end;
}

// A document poster: the releaser with an unguarded Codeunit.Run by id, then Commit() in OnRun itself, row Key + 'X'.
codeunit 79529 "LT SQC Doc Poster"
{
    TableNo = "LT SQM Row";

    trigger OnRun()
    var
        Access: Codeunit "LT SQM Access";
    begin
        Codeunit.Run(Codeunit::"LT SQC Releaser", Rec);
        if not SuppressCommit then
            Commit();
        Access.InsertRow(CopyStr(Rec."Key" + 'X', 1, 30));
    end;

    var
        SuppressCommit: Boolean;
}

// A receipt poster: Commit(), "LT SQC Poster" through a guarded Run of a codeunit variable, row Key + 'Y', Commit().
codeunit 76079 "LT SQC Receipt Poster"
{
    TableNo = "LT SQM Row";

    trigger OnRun()
    begin
        Code(Rec);
    end;

    var
        SuppressCommit: Boolean;

    local procedure Code(Row: Record "LT SQM Row")
    var
        Poster: Codeunit "LT SQC Poster";
        Access: Codeunit "LT SQM Access";
    begin
        if not SuppressCommit then
            Commit();
        if Poster.Run(Row) then;
        Access.InsertRow(CopyStr(Row."Key" + 'Y', 1, 30));
        if not SuppressCommit then
            Commit();
    end;
}
