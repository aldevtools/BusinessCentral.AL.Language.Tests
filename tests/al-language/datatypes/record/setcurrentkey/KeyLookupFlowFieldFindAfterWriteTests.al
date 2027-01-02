// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-find-method
//   https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/record/record-next-method
// Scope: in-scope
// Fixtures used: Probe Observer (codeunit 69160); the tables of KeyLookupFlowFieldPartialKey.al, test codeunit 71469
// Probe (al-runner 10555): Find and then Next under a lookup FlowField key, after a write by another variable. Document B has
//   the lines 10 to 60, each with its own source, so each line sorts at the place of its number. One value per cell:
//   '<answer of Find>@<line after Find> <answer of Next>@<line after Next>'; '-' means that no Find was called.
//   Writes: Source and NextSource change only the source of the read line or of the line beside it; Move and MoveNext change
//   "Source Code" of that line; Insert, Delete, DeleteNext and Other change lines. The line beside is on the side of the Next
//   that leads into the set: below after FindLast, above otherwise.
// Facts:
//   - Find() is Find('=').
//   - After FindSet, FindFirst or FindLast (also after one Next) and a write of a lookup source only, Find('='), Find('=>'),
//     Find('=<') and Find('=><') answer true and keep the line, also when its place moved.
//   - Otherwise the search starts at the line as it was read, in the lines as they are now. A Find that finds nothing keeps
//     the line, and Next goes from the line as it was read.
// Not measured: Find('<'), Find('>'), Find('-') and Find('+'); temporary tables; other lookup types than Code and Integer;
//   permission sets.
// BC versions: measured on a local BC 28.5 only.
codeunit 71469 "REC KPK Find Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Observer: Codeunit "Probe Observer";
        OnRef: Boolean;
        IntegerKey: Boolean;

    [Test]
    procedure FindsAfterGetSearchFromTheRowAsRead()
    begin
        Prepare(false, false);
        Check('Get', 'Source', '=', 1, '0@30 1@40');
        Check('Get', 'Source', '=', -1, '0@30 -1@20');
        Check('Get', 'Source', '()', 1, '0@30 1@40');
        Check('Get', 'Source', '()', -1, '0@30 -1@20');
        Check('Get', 'Source', '=>', 1, '1@40 1@50');
        Check('Get', 'Source', '=>', -1, '1@40 -1@20');
        Check('Get', 'Source', '=<', 1, '1@20 1@40');
        Check('Get', 'Source', '=<', -1, '1@20 -1@10');
        Check('Get', 'Source', '=><', 1, '1@40 1@50');
        Check('Get', 'Source', '=><', -1, '1@40 -1@20');
        Check('Get', 'Move', '=>', 1, '1@40 1@50');
        Check('Get', 'Move', '=<', -1, '1@20 -1@10');
        Check('Get', 'None', '=><', 1, '1@30 1@40');
        Check('Get', 'NextSource', '=>', -1, '1@30 -1@40');
        Observer.Verify();
    end;

    [Test]
    procedure FindsAfterALineWriteSearchFromTheRowAsRead()
    begin
        Prepare(false, false);
        Check('FindSet', 'Move', '()', 1, '0@30 1@40');
        Check('FindSet', 'Move', '=>', 1, '1@40 1@50');
        Check('FindSet', 'Move', '=<', 1, '0@30 1@40');
        Check('FindSet', 'Move', '=><', -1, '1@40 0@40');
        Check('FindFirst', 'Move', '=', 1, '0@10 1@20');
        Check('FindFirst', 'Move', '=>', 1, '1@20 1@30');
        Check('FindFirst', 'Move', '=<', -1, '0@10 0@10');
        Check('FindFirst', 'Move', '=><', 1, '1@20 1@30');
        Check('FindLast', 'Move', '()', -1, '0@60 -1@50');
        Check('FindLast', 'Move', '=>', -1, '0@60 -1@50');
        Check('FindLast', 'Move', '=<', -1, '1@50 -1@40');
        Check('FindLast', 'Move', '=><', -1, '1@50 -1@40');
        Check('FindSet', 'MoveNext', '=>', -1, '1@30 -1@40');
        Check('Next', 'Move', '=>', 1, '1@40 1@50');
        Check('Next', 'Move', '=<', -1, '1@20 0@20');
        Check('Next', 'Move', '=><', 1, '1@40 1@50');
        Observer.Verify();
    end;

    [Test]
    procedure FindsAfterASetReadAndASourceWriteKeepTheRow()
    begin
        Prepare(false, false);
        Check('FindFirst', 'Source', '=', 1, '1@10 1@40');
        Check('FindFirst', 'Source', '()', 1, '1@10 1@40');
        Check('FindFirst', 'Source', '=>', 1, '1@10 1@40');
        Check('FindFirst', 'Source', '=<', 1, '1@10 1@40');
        Check('FindFirst', 'Source', '=><', 1, '1@10 1@40');
        Check('FindFirst', 'NextSource', '=', -1, '1@10 0@10');
        Check('FindFirst', 'NextSource', '=>', -1, '1@10 0@10');
        Check('FindFirst', 'NextSource', '=><', 1, '1@10 1@30');
        Check('FindSet', 'Source', '=', 1, '1@30 1@40');
        Check('FindSet', 'Source', '=>', 1, '1@30 1@40');
        Check('FindSet', 'Source', '=<', -1, '1@30 0@30');
        Check('FindSet', 'NextSource', '=>', 1, '1@30 1@50');
        Check('FindSet', 'NextSource', '=><', -1, '1@30 0@30');
        Check('FindLast', 'Source', '()', -1, '1@60 -1@30');
        Check('FindLast', 'Source', '=<', -1, '1@60 -1@30');
        Check('FindLast', 'Source', '=><', 1, '1@60 0@60');
        Check('FindLast', 'NextSource', '=>', 1, '1@60 0@60');
        Check('Next', 'Source', '=>', 1, '1@30 1@40');
        Check('Next', 'Source', '=<', -1, '1@30 -1@20');
        Check('Next', 'NextSource', '=><', -1, '1@30 -1@20');
        Observer.Verify();
    end;

    [Test]
    procedure WithoutAFindTheKeptRowDiffers()
    begin
        Prepare(false, false);
        Check('FindFirst', 'Source', 'no', 1, '-@10 1@20');
        Check('FindFirst', 'NextSource', 'no', -1, '-@10 0@10');
        Check('FindLast', 'Source', 'no', -1, '-@60 -1@50');
        Check('FindSet', 'Source', 'no', 1, '-@30 1@40');
        Check('Get', 'Source', 'no', 1, '-@30 1@40');
        Observer.Verify();
    end;

    // 'out': a Find('=') under a filter that leaves out every line; the filter is removed before Next.
    [Test]
    procedure AFindFilteredOutKeepsTheRowAsRead()
    begin
        Prepare(false, false);
        Check('Get', 'Source', 'out', 1, '0@30 1@40');
        Check('Get', 'None', 'out', -1, '0@30 -1@20');
        Check('FindSet', 'NextSource', 'out', 1, '0@30 1@50');
        Check('FindFirst', 'Source', 'out', 1, '0@10 1@20');
        Check('FindFirst', 'NextSource', 'out', -1, '0@10 -1@20');
        Check('FindLast', 'Source', 'out', -1, '0@60 -1@50');
        Observer.Verify();
    end;

    [Test]
    procedure NextAfterAFindSeesInsertsDeletesAndOtherFields()
    begin
        Prepare(false, false);
        Check('Get', 'Insert', '=', 1, '1@30 1@35');
        Check('Get', 'Delete', '=', 1, '0@30 1@40');
        Check('Get', 'Delete', '=', -1, '0@30 -1@20');
        Check('Get', 'DeleteNext', '=', 1, '1@30 1@50');
        Check('Get', 'Other', '=', 1, '1@30 1@40');
        Check('FindSet', 'Insert', '=', 1, '1@30 1@35');
        Check('FindSet', 'Delete', '=', 1, '0@30 1@40');
        Check('FindSet', 'DeleteNext', '=', 1, '1@30 1@50');
        Check('FindSet', 'Other', '=', 1, '1@30 1@40');
        Check('FindFirst', 'Insert', '=', 1, '1@10 1@15');
        Check('FindLast', 'DeleteNext', '=', -1, '1@60 -1@40');
        Observer.Verify();
    end;

    [Test]
    procedure GetBySystemIdFindsLikeGet()
    begin
        Prepare(false, false);
        Check('GetBySystemId', 'Source', '=', 1, '0@30 1@40');
        Check('GetBySystemId', 'Source', '=', -1, '0@30 -1@20');
        Check('GetBySystemId', 'Move', '=', 1, '0@30 1@40');
        Check('GetBySystemId', 'NextSource', '=', 1, '1@30 1@50');
        Observer.Verify();
    end;

    [Test]
    procedure FindsThroughARecordRef()
    begin
        Prepare(true, false);
        Check('Get', 'Source', '=', 1, '0@30 1@40');
        Check('Get', 'Source', '=>', 1, '1@40 1@50');
        Check('FindSet', 'Move', '=<', 1, '0@30 1@40');
        Check('FindFirst', 'Source', '()', 1, '1@10 1@40');
        Check('FindFirst', 'Source', '=><', 1, '1@10 1@40');
        Check('FindLast', 'Source', 'no', -1, '-@60 -1@50');
        Check('FindLast', 'Source', '=<', -1, '1@60 -1@30');
        Check('Next', 'Source', '=>', 1, '1@30 1@40');
        Observer.Verify();
    end;

    [Test]
    procedure FindsUnderAnIntegerLookupKey()
    begin
        Prepare(false, true);
        Check('Get', 'Source', '=>', 1, '1@40 1@50');
        Check('Get', 'Source', '=<', -1, '1@20 -1@10');
        Check('FindSet', 'Move', '=><', 1, '1@40 1@50');
        Check('FindFirst', 'Source', '()', 1, '1@10 1@40');
        Check('FindFirst', 'Source', 'no', 1, '-@10 1@20');
        Check('FindLast', 'Source', '=>', -1, '1@60 -1@30');
        Check('FindLast', 'NextSource', '=', 1, '1@60 0@60');
        Check('Next', 'Source', '=><', -1, '1@30 -1@20');
        Observer.Verify();
    end;

    [Test]
    procedure FindsUnderAnIntegerLookupKeyThroughARecordRef()
    begin
        Prepare(true, true);
        Check('Get', 'Move', '=>', 1, '1@40 1@50');
        Check('FindSet', 'Source', '=>', 1, '1@30 1@40');
        Check('FindFirst', 'NextSource', '=><', -1, '1@10 0@10');
        Check('FindLast', 'Source', '=><', -1, '1@60 -1@30');
        Check('Get', 'Source', '=', -1, '0@30 -1@20');
        Observer.Verify();
    end;

    // A call on a RecordRef between Get of line 30 and Next, without a write: '<answer of Next>@<line>'.
    [Test]
    procedure RecordRefCallBeforeNext()
    begin
        Prepare(true, false);
        CheckCall('None', 1, '1@40');
        CheckCall('None', -1, '-1@20');
        CheckCall('SetPositionOfRow50', 1, '1@40');
        CheckCall('SetPositionOfRow50', -1, '-1@30');
        CheckCall('SetPositionOfItsRow', 1, '1@40');
        CheckCall('SetPositionOfItsRow', -1, '-1@20');
        CheckCall('AscendingFalse', 1, '1@20');
        CheckCall('AscendingFalse', -1, '-1@40');
        CheckCall('SetRecFilter', 1, '0@30');
        CheckCall('SetRecFilter', -1, '0@30');
        CheckCall('Mark', 1, '1@40');
        CheckCall('Mark', -1, '-1@20');
        CheckCall('ClearMarks', 1, '1@40');
        CheckCall('ClearMarks', -1, '-1@20');
        CheckCall('SetViewOfItsView', 1, '1@40');
        CheckCall('SetViewOfItsView', -1, '-1@20');
        CheckCall('GetBySystemIdWithoutARow', 1, '1@40');
        CheckCall('GetBySystemIdWithoutARow', -1, '-1@20');
        CheckCall('MarkedOnly', 1, '0@30');
        CheckCall('MarkedOnly', -1, '0@30');
        Observer.Verify();
    end;

    local procedure Prepare(ThroughRef: Boolean; ByInteger: Boolean)
    begin
        Clear(Observer);
        OnRef := ThroughRef;
        IntegerKey := ByInteger;
    end;

    local procedure Check(ReadName: Text; WriteName: Text; FindName: Text; By: Integer; Expected: Text)
    var
        Name: Text;
    begin
        Name := ReadName + ' ' + WriteName + ' ' + FindName + ' ' + Format(By);
        Observer.Observe(Name, ReadWriteFindNext(ReadName, WriteName, FindName, By));
        Observer.Expect(Name, Expected);
    end;

    local procedure CheckCall(CallName: Text; By: Integer; Expected: Text)
    var
        Name: Text;
    begin
        Name := CallName + ' ' + Format(By);
        Observer.Observe(Name, CallThenNext(CallName, By));
        Observer.Expect(Name, Expected);
    end;

    local procedure ReadWriteFindNext(ReadName: Text; WriteName: Text; FindName: Text; By: Integer): Text
    var
        Line: Record "REC KPK Two Line";
        Ref: RecordRef;
        Answer: Text;
        Row: Integer;
        Side: Integer;
        Steps: Integer;
    begin
        Seed();
        SetView(Line);
        Side := 1;
        case ReadName of
            'FindSet':
                Line.SetFilter("Line No.", '30..');
            'Next':
                Line.SetFilter("Line No.", '20..');
            'FindLast':
                Side := -1;
        end;
        if OnRef then begin
            Ref.GetTable(Line);
            ReadRef(Ref, ReadName);
            Row := Ref.Field(2).Value();
        end else begin
            ReadRecord(Line, ReadName);
            Row := Line."Line No.";
        end;
        DoWrite(WriteName, Row, Side);
        if OnRef then begin
            Answer := FindRef(Ref, FindName);
            Row := Ref.Field(2).Value();
            Answer += '@' + Format(Row);
            Steps := Ref.Next(By);
            Row := Ref.Field(2).Value();
        end else begin
            Answer := FindRecord(Line, FindName);
            Answer += '@' + Format(Line."Line No.");
            Steps := Line.Next(By);
            Row := Line."Line No.";
        end;
        exit(Answer + ' ' + Format(Steps) + '@' + Format(Row));
    end;

    local procedure CallThenNext(CallName: Text; By: Integer): Text
    var
        Line: Record "REC KPK Two Line";
        Other: Record "REC KPK Two Line";
        Ref: RecordRef;
        Steps: Integer;
        Row: Integer;
    begin
        Seed();
        SetView(Line);
        Ref.GetTable(Line);
        Ref.Get(RecordIdOf(30));
        case CallName of
            'SetPositionOfRow50':
                begin
                    Other.Get('B', 50);
                    Ref.SetPosition(Other.GetPosition());
                end;
            'SetPositionOfItsRow':
                Ref.SetPosition(Ref.GetPosition());
            'AscendingFalse':
                Ref.Ascending(false);
            'SetRecFilter':
                Ref.SetRecFilter();
            'Mark':
                Ref.Mark(true);
            'ClearMarks':
                Ref.ClearMarks();
            'SetViewOfItsView':
                Ref.SetView(Ref.GetView());
            'GetBySystemIdWithoutARow':
                if Ref.GetBySystemId(CreateGuid()) then;
            'MarkedOnly':
                Ref.MarkedOnly(true);
        end;
        Steps := Ref.Next(By);
        Row := Ref.Field(2).Value();
        exit(Format(Steps) + '@' + Format(Row));
    end;

    local procedure SetView(var Line: Record "REC KPK Two Line")
    begin
        if IntegerKey then
            Line.SetCurrentKey("Lookup Integer")
        else
            Line.SetCurrentKey("Lookup Code");
        Line.SetRange("Document No.", 'B');
    end;

    local procedure ReadRecord(var Line: Record "REC KPK Two Line"; ReadName: Text)
    begin
        case ReadName of
            'Get':
                Line.Get('B', 30);
            'GetBySystemId':
                Line.GetBySystemId(SystemIdOf(30));
            'FindSet':
                Line.FindSet();
            'FindFirst':
                Line.FindFirst();
            'FindLast':
                Line.FindLast();
            'Next':
                begin
                    Line.FindSet();
                    Line.Next();
                end;
        end;
    end;

    local procedure ReadRef(var Ref: RecordRef; ReadName: Text)
    begin
        case ReadName of
            'Get':
                Ref.Get(RecordIdOf(30));
            'GetBySystemId':
                Ref.GetBySystemId(SystemIdOf(30));
            'FindSet':
                Ref.FindSet();
            'FindFirst':
                Ref.FindFirst();
            'FindLast':
                Ref.FindLast();
            'Next':
                begin
                    Ref.FindSet();
                    Ref.Next();
                end;
        end;
    end;

    local procedure FindRecord(var Line: Record "REC KPK Two Line"; FindName: Text): Text
    var
        Found: Boolean;
    begin
        case FindName of
            'no':
                exit('-');
            '=':
                Found := Line.Find('=');
            '()':
                Found := Line.Find();
            '=>':
                Found := Line.Find('=>');
            '=<':
                Found := Line.Find('=<');
            '=><':
                Found := Line.Find('=><');
            'out':
                begin
                    Line.SetRange(Stored, 99);
                    Found := Line.Find('=');
                    Line.SetRange(Stored);
                end;
        end;
        exit(Format(Found, 0, 2));
    end;

    local procedure FindRef(var Ref: RecordRef; FindName: Text): Text
    var
        Found: Boolean;
    begin
        case FindName of
            'no':
                exit('-');
            '=':
                Found := Ref.Find('=');
            '()':
                Found := Ref.Find();
            '=>':
                Found := Ref.Find('=>');
            '=<':
                Found := Ref.Find('=<');
            '=><':
                Found := Ref.Find('=><');
        end;
        exit(Format(Found, 0, 2));
    end;

    local procedure DoWrite(WriteName: Text; Row: Integer; Side: Integer)
    var
        Line: Record "REC KPK Two Line";
    begin
        case WriteName of
            'Source':
                MoveSource(Row, Row + Side * 25);
            'NextSource':
                MoveSource(Row + Side * 10, Row - Side * 5);
            'Insert':
                AddLine(Row + Side * 5);
            'Delete':
                begin
                    Line.Get('B', Row);
                    Line.Delete();
                end;
            'DeleteNext':
                begin
                    Line.Get('B', Row + Side * 10);
                    Line.Delete();
                end;
            'Move':
                begin
                    Line.Get('B', Row);
                    Line."Source Code" := CodeOf(Row + Side * 25);
                    Line.Modify();
                end;
            'MoveNext':
                begin
                    Line.Get('B', Row + Side * 10);
                    Line."Source Code" := CodeOf(Row - Side * 5);
                    Line.Modify();
                end;
            'Other':
                begin
                    Line.Get('B', Row);
                    Line.Stored := 1;
                    Line.Modify();
                end;
        end;
    end;

    local procedure MoveSource(LineNo: Integer; Place: Integer)
    var
        Source: Record "REC KPK Source";
    begin
        Source.Get(CodeOf(LineNo));
        Source."Lookup Code" := CodeOf(Place);
        Source."Lookup Integer" := Place;
        Source.Modify();
    end;

    local procedure CodeOf(Place: Integer): Code[10]
    begin
        exit('C' + PadStr('', 3 - StrLen(Format(Place)), '0') + Format(Place));
    end;

    local procedure RecordIdOf(LineNo: Integer): RecordId
    var
        Line: Record "REC KPK Two Line";
    begin
        Line.Get('B', LineNo);
        exit(Line.RecordId());
    end;

    local procedure SystemIdOf(LineNo: Integer): Guid
    var
        Line: Record "REC KPK Two Line";
    begin
        Line.Get('B', LineNo);
        exit(Line.SystemId);
    end;

    local procedure AddLine(LineNo: Integer)
    var
        Line: Record "REC KPK Two Line";
    begin
        Line."Document No." := 'B';
        Line."Line No." := LineNo;
        Line."Source Code" := CodeOf(LineNo);
        Line."Unique No." := LineNo;
        Line.Insert();
    end;

    // Sources at the places 5 to 95, lines 10 to 60.
    local procedure Seed()
    var
        Line: Record "REC KPK Two Line";
        Source: Record "REC KPK Source";
        I: Integer;
    begin
        Line.DeleteAll();
        Source.DeleteAll();
        for I := 1 to 19 do begin
            Source.Init();
            Source."Code" := CodeOf(I * 5);
            Source."Lookup Code" := Source."Code";
            Source."Lookup Integer" := I * 5;
            Source.Insert();
        end;
        for I := 1 to 6 do
            AddLine(I * 10);
    end;
}
