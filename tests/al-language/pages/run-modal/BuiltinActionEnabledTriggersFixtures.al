// Fixtures of the BuiltinActionEnabledTriggers tests: one trigger log and one subscriber codeunit per page type.

codeunit 67002 "PGA BT L Log"
{
    SingleInstance = true;

    var
        Names: Text;

    procedure Reset()
    begin
        Names := '';
    end;

    procedure Add(N: Text)
    begin
        if StrPos(Names, N + '+') = 0 then
            Names += N + '+';
    end;

    procedure Get(): Text
    begin
        exit(Names);
    end;
}

codeunit 67012 "PGA BT L Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"PGA BT L EPOpen", OnOpenPageEvent, '', false, false)]
    local procedure SEPOpen(var Rec: Record "PGA BT L Row")
    var
        Log: Codeunit "PGA BT L Log";
    begin
        Log.Add('EPOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA BT L EPGet", OnAfterGetRecordEvent, '', false, false)]
    local procedure SEPGet(var Rec: Record "PGA BT L Row")
    var
        Log: Codeunit "PGA BT L Log";
    begin
        Log.Add('EPGet');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT L RowETIns", OnAfterInsertEvent, '', false, false)]
    local procedure SETIns(var Rec: Record "PGA BT L RowETIns"; RunTrigger: Boolean)
    var
        Log: Codeunit "PGA BT L Log";
    begin
        Log.Add('ETIns');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT L RowETVal", OnBeforeValidateEvent, 'Name', false, false)]
    local procedure SETVal(var Rec: Record "PGA BT L RowETVal")
    var
        Log: Codeunit "PGA BT L Log";
    begin
        Log.Add('ETVal');
    end;
}

codeunit 67004 "PGA BT C Log"
{
    SingleInstance = true;

    var
        Names: Text;

    procedure Reset()
    begin
        Names := '';
    end;

    procedure Add(N: Text)
    begin
        if StrPos(Names, N + '+') = 0 then
            Names += N + '+';
    end;

    procedure Get(): Text
    begin
        exit(Names);
    end;
}

codeunit 67013 "PGA BT C Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"PGA BT C EPOpen", OnOpenPageEvent, '', false, false)]
    local procedure SEPOpen(var Rec: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('EPOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA BT C EPGet", OnAfterGetRecordEvent, '', false, false)]
    local procedure SEPGet(var Rec: Record "PGA BT C Row")
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('EPGet');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT C RowETIns", OnAfterInsertEvent, '', false, false)]
    local procedure SETIns(var Rec: Record "PGA BT C RowETIns"; RunTrigger: Boolean)
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('ETIns');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT C RowETVal", OnBeforeValidateEvent, 'Name', false, false)]
    local procedure SETVal(var Rec: Record "PGA BT C RowETVal")
    var
        Log: Codeunit "PGA BT C Log";
    begin
        Log.Add('ETVal');
    end;
}

codeunit 67005 "PGA BT W Log"
{
    SingleInstance = true;

    var
        Names: Text;

    procedure Reset()
    begin
        Names := '';
    end;

    procedure Add(N: Text)
    begin
        if StrPos(Names, N + '+') = 0 then
            Names += N + '+';
    end;

    procedure Get(): Text
    begin
        exit(Names);
    end;
}

codeunit 67014 "PGA BT W Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"PGA BT W EPOpen", OnOpenPageEvent, '', false, false)]
    local procedure SEPOpen(var Rec: Record "PGA BT W Row")
    var
        Log: Codeunit "PGA BT W Log";
    begin
        Log.Add('EPOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA BT W EPGet", OnAfterGetRecordEvent, '', false, false)]
    local procedure SEPGet(var Rec: Record "PGA BT W Row")
    var
        Log: Codeunit "PGA BT W Log";
    begin
        Log.Add('EPGet');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT W RowETIns", OnAfterInsertEvent, '', false, false)]
    local procedure SETIns(var Rec: Record "PGA BT W RowETIns"; RunTrigger: Boolean)
    var
        Log: Codeunit "PGA BT W Log";
    begin
        Log.Add('ETIns');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT W RowETVal", OnBeforeValidateEvent, 'Name', false, false)]
    local procedure SETVal(var Rec: Record "PGA BT W RowETVal")
    var
        Log: Codeunit "PGA BT W Log";
    begin
        Log.Add('ETVal');
    end;
}

codeunit 67009 "PGA BT N Log"
{
    SingleInstance = true;

    var
        Names: Text;

    procedure Reset()
    begin
        Names := '';
    end;

    procedure Add(N: Text)
    begin
        if StrPos(Names, N + '+') = 0 then
            Names += N + '+';
    end;

    procedure Get(): Text
    begin
        exit(Names);
    end;
}

codeunit 67016 "PGA BT N Subs"
{
    [EventSubscriber(ObjectType::Page, Page::"PGA BT N EPOpen", OnOpenPageEvent, '', false, false)]
    local procedure SEPOpen(var Rec: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('EPOpen');
    end;

    [EventSubscriber(ObjectType::Page, Page::"PGA BT N EPGet", OnAfterGetRecordEvent, '', false, false)]
    local procedure SEPGet(var Rec: Record "PGA BT N Row")
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('EPGet');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT N RowETIns", OnAfterInsertEvent, '', false, false)]
    local procedure SETIns(var Rec: Record "PGA BT N RowETIns"; RunTrigger: Boolean)
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('ETIns');
    end;

    [EventSubscriber(ObjectType::Table, Database::"PGA BT N RowETVal", OnBeforeValidateEvent, 'Name', false, false)]
    local procedure SETVal(var Rec: Record "PGA BT N RowETVal")
    var
        Log: Codeunit "PGA BT N Log";
    begin
        Log.Add('ETVal');
    end;
}
