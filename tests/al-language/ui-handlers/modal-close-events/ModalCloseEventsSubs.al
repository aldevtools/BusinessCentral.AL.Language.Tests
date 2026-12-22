codeunit 75602 "LT MX Subs"
{
    EventSubscriberInstance = StaticAutomatic;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1KTBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1KTBN(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1KTBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1KTBN", 'OnClosePageEvent', '', false, false)]
    local procedure C1KTBN()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1KTBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1KUBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1KUBN(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1KUBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1KUBN", 'OnClosePageEvent', '', false, false)]
    local procedure C1KUBN()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1KUBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTBE", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LTBE(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LTBE', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTBE", 'OnClosePageEvent', '', false, false)]
    local procedure C1LTBE(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTBE.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LTBN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LTBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTBN", 'OnClosePageEvent', '', false, false)]
    local procedure C1LTBN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTCE", 'OnClosePageEvent', '', false, false)]
    local procedure C1LTCE(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTCE.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTCN", 'OnClosePageEvent', '', false, false)]
    local procedure C1LTCN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LTCN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTQE", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LTQE(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LTQE', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LTQN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LTQN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LTQN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUBE", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LUBE(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LUBE', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUBE", 'OnClosePageEvent', '', false, false)]
    local procedure C1LUBE(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUBE.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LUBN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LUBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUBN", 'OnClosePageEvent', '', false, false)]
    local procedure C1LUBN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUCE", 'OnClosePageEvent', '', false, false)]
    local procedure C1LUCE(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUCE.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUCN", 'OnClosePageEvent', '', false, false)]
    local procedure C1LUCN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('1LUCN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUQE", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LUQE(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LUQE', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P1LUQN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q1LUQN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('1LUQN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LTBE", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q2LTBE(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('2LTBE', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LTBE", 'OnClosePageEvent', '', false, false)]
    local procedure C2LTBE(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTBE.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LTBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q2LTBN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('2LTBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LTBN", 'OnClosePageEvent', '', false, false)]
    local procedure C2LTBN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LTCN", 'OnClosePageEvent', '', false, false)]
    local procedure C2LTCN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LTCN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LTQN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q2LTQN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('2LTQN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LUBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q2LUBN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('2LUBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P2LUBN", 'OnClosePageEvent', '', false, false)]
    local procedure C2LUBN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('2LUBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P3LTBE", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q3LTBE(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('3LTBE', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P3LTBE", 'OnClosePageEvent', '', false, false)]
    local procedure C3LTBE(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('3LTBE.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P3LTBN", 'OnQueryClosePageEvent', '', false, false)]
    local procedure Q3LTBN(var Rec: Record "LT MX Row"; var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('3LTBN', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX P3LTBN", 'OnClosePageEvent', '', false, false)]
    local procedure C3LTBN(var Rec: Record "LT MX Row")
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('3LTBN.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H158", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QH158(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('H', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H158", 'OnClosePageEvent', '', false, false)]
    local procedure CH158()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H161", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QH161(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('H', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H161", 'OnClosePageEvent', '', false, false)]
    local procedure CH161()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H186", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QH186(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('H', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H186", 'OnClosePageEvent', '', false, false)]
    local procedure CH186()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H189", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QH189(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('H', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H189", 'OnClosePageEvent', '', false, false)]
    local procedure CH189()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H213", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QH213(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('H', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H213", 'OnClosePageEvent', '', false, false)]
    local procedure CH213()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.ce');
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H215", 'OnQueryClosePageEvent', '', false, false)]
    local procedure QH215(var AllowClose: Boolean)
    var
        T: Codeunit "LT MX Trace";
    begin
        T.QueryEvent('H', AllowClose);
    end;

    [EventSubscriber(ObjectType::Page, Page::"LT MX H215", 'OnClosePageEvent', '', false, false)]
    local procedure CH215()
    var
        T: Codeunit "LT MX Trace";
    begin
        T.Mark('H.ce');
    end;
}
