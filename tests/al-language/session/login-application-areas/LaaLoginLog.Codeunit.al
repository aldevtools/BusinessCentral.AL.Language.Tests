// Holds what ApplicationArea() gave while this session logged in. Read by "LT LAA Values CU Isol" (90834).
// Only the first reading of each event is kept; the subscribers read and write nothing else.
codeunit 90830 "LT LAA Login Log"
{
    SingleInstance = true;

    var
        AfterLogin: Text;
        OpenCompleted: Text;
        AfterLoginSeen: Boolean;
        OpenCompletedSeen: Boolean;

    procedure AtAfterLogin(): Text
    begin
        if not AfterLoginSeen then
            exit('not fired');
        exit(AfterLogin);
    end;

    procedure AtOpenCompleted(): Text
    begin
        if not OpenCompletedSeen then
            exit('not fired');
        exit(OpenCompleted);
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"System Initialization", 'OnAfterLogin', '', false, false)]
    local procedure OnAfterLogin()
    begin
        if AfterLoginSeen then
            exit;
        AfterLoginSeen := true;
        AfterLogin := ApplicationArea();
    end;

    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Company Triggers", 'OnCompanyOpenCompleted', '', false, false)]
    local procedure OnCompanyOpenCompleted()
    begin
        if OpenCompletedSeen then
            exit;
        OpenCompletedSeen := true;
        OpenCompleted := ApplicationArea();
    end;
}
