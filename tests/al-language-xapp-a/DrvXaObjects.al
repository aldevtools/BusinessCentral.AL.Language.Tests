// Tables of cross-app fixture A for the DeleteAll(true) row probe (al-runner issue 10441): "LT DRV XApp Row" (93978), whose own
// OnDelete logs Rec as each DeleteAll(true) row's trigger sees it and then changes Rec's view by the row's Mode, and
// "LT DRV XApp Log" (93979), the log those triggers write (a table: this app cannot reach the test app's log codeunit).
// Test: tests/al-language/datatypes/record/deleteall/DeleteAllRowViewTests.al (codeunit 62856), the cells "a table of another app".
// local object: the OnDelete trigger of a table that another app owns is under test, run by a DeleteAll(true) of the test app.

table 93978 "LT DRV XApp Row"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { }
        field(2; Note; Text[30]) { }
        field(3; Grp; Integer) { }
        field(4; Mode; Code[20]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }

    trigger OnDelete()
    begin
        AddLog('D ' + Format("Entry No.") + ' n=' + Note + ' f=' + GetFilters());
        case Mode of
            'RANGE':
                SetRange("Entry No.", "Entry No.");
            'R3':
                SetRange("Entry No.", 3);
            else
                exit;
        end;
        AddLog('A ' + Format("Entry No.") + ' f=' + GetFilters() + ' v=' + GetView());
    end;

    local procedure AddLog(Line: Text)
    var
        LogLine: Record "LT DRV XApp Log";
    begin
        LogLine.Init();
        LogLine."Entry No." := 0;
        LogLine.Line := CopyStr(Line, 1, MaxStrLen(LogLine.Line));
        LogLine.Insert();
    end;
}

table 93979 "LT DRV XApp Log"
{
    DataClassification = CustomerContent;

    fields
    {
        field(1; "Entry No."; Integer) { AutoIncrement = true; }
        field(2; Line; Text[250]) { }
    }

    keys
    {
        key(PK; "Entry No.") { Clustered = true; }
    }
}
