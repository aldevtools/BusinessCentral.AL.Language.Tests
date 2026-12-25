// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/testfield/testfield-asdatetime-method
// Scope: in-scope
// Fixtures used: Probe Observer (69160)
// local object: the test writes the user's time zone, commits, and reads in a background session that writes its own table.
// Probe: what TestPage field AsDateTime() answers for a Time control in a session whose time zone is not UTC (al-runner 11458).
//   The test sets "Time Zone" of the user's User Personalization row and starts a background session, which reads the page
//   and writes what it saw, with the zone its own session reports and a local DateTime to show the offset in force.
// BC versions: 27-29

table 69655 "LT ADS Result"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; Run; Text[30]) { }
        field(2; Item; Text[30]) { }
        field(3; Answer; Text[250]) { }
    }
    keys
    {
        key(PK; Run, Item) { Clustered = true; }
    }
}

page 69656 "LT ADS Times"
{
    PageType = Card;
    ApplicationArea = All;
    Caption = 'LT ADS Times';

    layout
    {
        area(Content)
        {
            group(General)
            {
                field(TimeBlank; TimeBlank) { ApplicationArea = All; }
                field(TimeMorning; TimeMorning) { ApplicationArea = All; }
                field(TimeEarly; TimeEarly) { ApplicationArea = All; }
                field(TimeLate; TimeLate) { ApplicationArea = All; }
                field(DtSet; DtSet) { ApplicationArea = All; }
            }
        }
    }

    trigger OnOpenPage()
    begin
        TimeMorning := 102030T;
        TimeEarly := 000001T;
        TimeLate := 235959.999T;
        DtSet := CreateDateTime(DMY2Date(1, 2, 2024), 102030T);
    end;

    var
        TimeBlank: Time;
        TimeMorning: Time;
        TimeEarly: Time;
        TimeLate: Time;
        DtSet: DateTime;
}

codeunit 69656 "LT ADS Zone Worker"
{
    TableNo = "LT ADS Result";

    trigger OnRun()
    var
        Settings: SessionSettings;
    begin
        RunName := Rec.Run;
        Settings.Init();
        Write('zone', Settings.TimeZone());
        Write('local noon', Format(CreateDateTime(DMY2Date(1, 2, 2024), 120000T), 0, 9));
        ReadPage();
        Write('done', 'Yes');
    end;

    var
        RunName: Text[30];
        P: TestPage "LT ADS Times";

    local procedure ReadPage()
    begin
        if not TryOpen() then begin
            Write('open', GetLastErrorText());
            exit;
        end;
        Read('TimeBlank');
        Read('TimeMorning');
        Read('TimeEarly');
        Read('TimeLate');
        Read('DtSet');
        P.Close();
    end;

    local procedure Read(Which: Text)
    var
        Answer: Text;
    begin
        if TryRead(Which, Answer) then
            Write(CopyStr(Which, 1, 30), CopyStr(Answer, 1, 250))
        else
            Write(CopyStr(Which, 1, 30), CopyStr(GetLastErrorText() + '|' + GetLastErrorCode(), 1, 250));
    end;

    local procedure Write(Item: Text[30]; Answer: Text)
    var
        Result: Record "LT ADS Result";
    begin
        Result.Run := RunName;
        Result.Item := Item;
        Result.Answer := CopyStr(Answer, 1, 250);
        Result.Insert();
        Commit();
    end;

    [TryFunction]
    local procedure TryOpen()
    begin
        P.OpenView();
    end;

    [TryFunction]
    local procedure TryRead(Which: Text; var Answer: Text)
    var
        Value: DateTime;
    begin
        case Which of
            'TimeBlank':
                Value := P.TimeBlank.AsDateTime();
            'TimeMorning':
                Value := P.TimeMorning.AsDateTime();
            'TimeEarly':
                Value := P.TimeEarly.AsDateTime();
            'TimeLate':
                Value := P.TimeLate.AsDateTime();
            'DtSet':
                Value := P.DtSet.AsDateTime();
        end;
        Answer := 'ok ' + Format(Value, 0, 9) + ' date ' + Format(DT2Date(Value), 0, 9) + ' time ' + Format(DT2Time(Value), 0, 9);
    end;
}

codeunit 69657 "LT ADS Zone Tests"
{
    Subtype = Test;
    TestPermissions = Disabled;
    RequiredTestIsolation = Disabled;

    var
        Observer: Codeunit "Probe Observer";

    [Test]
    procedure TestField_AsDateTime_TimeUtcZone_Background()
    begin
        RunInZone('utc', 'UTC');
    end;

    [Test]
    procedure TestField_AsDateTime_TimeUtcZone_Background_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDateTime_TimeIndia_Background()
    begin
        RunInZone('india', 'India Standard Time');
    end;

    [Test]
    procedure TestField_AsDateTime_TimeIndia_Background_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDateTime_TimePacific_Background()
    begin
        RunInZone('pacific', 'Pacific Standard Time');
    end;

    [Test]
    procedure TestField_AsDateTime_TimePacific_Background_More1()
    begin
        Observer.More();
    end;

    [Test]
    procedure TestField_AsDateTime_TimeWestEurope_Background()
    begin
        RunInZone('europe', 'W. Europe Standard Time');
    end;

    [Test]
    procedure TestField_AsDateTime_TimeWestEurope_Background_More1()
    begin
        Observer.More();
    end;

    local procedure RunInZone(Run: Text[30]; Zone: Text)
    var
        Result: Record "LT ADS Result";
        Param: Record "LT ADS Result";
        UserPers: Record "User Personalization";
        Saved: Record "User Personalization";
        SessionId: Integer;
        HadRow: Boolean;
        Started: Boolean;
        Tries: Integer;
    begin
        Initialize();
        HadRow := Saved.Get(UserSecurityId());
        if HadRow then begin
            UserPers := Saved;
            UserPers."Time Zone" := CopyStr(Zone, 1, MaxStrLen(UserPers."Time Zone"));
            UserPers.Modify();
        end else begin
            UserPers."User SID" := UserSecurityId();
            UserPers."Time Zone" := CopyStr(Zone, 1, MaxStrLen(UserPers."Time Zone"));
            UserPers.Insert();
        end;
        Commit();
        Param.Run := Run;
        ClearLastError();
        Started := TryStart(SessionId, Param);
        Observer.Observe('start_ok', Format(Started));
        Observer.ObserveError('start');
        if Started then
            while Session.IsSessionActive(SessionId) and (Tries < 600) do begin
                Sleep(100);
                Tries += 1;
            end;
        if HadRow then begin
            UserPers.Get(UserSecurityId());
            UserPers."Time Zone" := Saved."Time Zone";
            UserPers.Modify();
        end else
            if UserPers.Get(UserSecurityId()) then
                UserPers.Delete();
        Commit();
        Observer.Observe('row at start', Format(HadRow));
        Result.SetRange(Run, Run);
        if Result.FindSet() then
            repeat
                Observer.Observe(Result.Item, Result.Answer);
            until Result.Next() = 0;
        Observer.Finish();
    end;

    local procedure Initialize()
    var
        Result: Record "LT ADS Result";
    begin
        Result.DeleteAll();
    end;

    // Trapped, so that a refused start still restores the time zone.
    [TryFunction]
    local procedure TryStart(var SessionId: Integer; var Param: Record "LT ADS Result")
    begin
        Session.StartSession(SessionId, Codeunit::"LT ADS Zone Worker", CompanyName(), Param);
    end;
}
