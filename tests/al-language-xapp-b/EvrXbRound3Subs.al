codeunit 54130 "XB EVR3Plain"
{
    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, false)]
    local procedure RC_TF(var Log: Text)
    begin
        Log += 'P.RC_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', false, true)]
    local procedure RC_FT(var Log: Text)
    begin
        Log += 'P.RC_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, true)]
    local procedure RC_TT(var Log: Text)
    begin
        Log += 'P.RC_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnBiz', '', false, false)]
    local procedure RC_Biz(var Log: Text)
    begin
        Log += 'P.RC_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, false)]
    local procedure CD_TF(var Log: Text)
    begin
        Log += 'P.CD_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', false, true)]
    local procedure CD_FT(var Log: Text)
    begin
        Log += 'P.CD_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, true)]
    local procedure CD_TT(var Log: Text)
    begin
        Log += 'P.CD_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnBiz', '', false, false)]
    local procedure CD_Biz(var Log: Text)
    begin
        Log += 'P.CD_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, false)]
    local procedure HP_TF(var Log: Text)
    begin
        Log += 'P.HP_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', false, true)]
    local procedure HP_FT(var Log: Text)
    begin
        Log += 'P.HP_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, true)]
    local procedure HP_TT(var Log: Text)
    begin
        Log += 'P.HP_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnBiz', '', false, false)]
    local procedure HP_Biz(var Log: Text)
    begin
        Log += 'P.HP_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnBiz', '', false, false)]
    local procedure Doc_Biz(var Log: Text)
    begin
        Log += 'P.Doc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Business Manager Role Center", 'PrbOnPublic', '', false, false)]
    local procedure XRC_FF(var Log: Text)
    begin
        Log += 'P.XRC_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Check Availability", 'PrbOnPublic', '', false, false)]
    local procedure XCD_FF(var Log: Text)
    begin
        Log += 'P.XCD_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Headline RC Business Manager", 'PrbOnPublic', '', false, false)]
    local procedure XHP_FF(var Log: Text)
    begin
        Log += 'P.XHP_FF|';
    end;
}

codeunit 54131 "XB EVR3Single"
{
    SingleInstance = true;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, false)]
    local procedure RC_TF(var Log: Text)
    begin
        Log += 'S.RC_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', false, true)]
    local procedure RC_FT(var Log: Text)
    begin
        Log += 'S.RC_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, true)]
    local procedure RC_TT(var Log: Text)
    begin
        Log += 'S.RC_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnBiz', '', false, false)]
    local procedure RC_Biz(var Log: Text)
    begin
        Log += 'S.RC_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, false)]
    local procedure CD_TF(var Log: Text)
    begin
        Log += 'S.CD_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', false, true)]
    local procedure CD_FT(var Log: Text)
    begin
        Log += 'S.CD_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, true)]
    local procedure CD_TT(var Log: Text)
    begin
        Log += 'S.CD_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnBiz', '', false, false)]
    local procedure CD_Biz(var Log: Text)
    begin
        Log += 'S.CD_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, false)]
    local procedure HP_TF(var Log: Text)
    begin
        Log += 'S.HP_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', false, true)]
    local procedure HP_FT(var Log: Text)
    begin
        Log += 'S.HP_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, true)]
    local procedure HP_TT(var Log: Text)
    begin
        Log += 'S.HP_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnBiz', '', false, false)]
    local procedure HP_Biz(var Log: Text)
    begin
        Log += 'S.HP_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnBiz', '', false, false)]
    local procedure Doc_Biz(var Log: Text)
    begin
        Log += 'S.Doc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Business Manager Role Center", 'PrbOnPublic', '', false, false)]
    local procedure XRC_FF(var Log: Text)
    begin
        Log += 'S.XRC_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Check Availability", 'PrbOnPublic', '', false, false)]
    local procedure XCD_FF(var Log: Text)
    begin
        Log += 'S.XCD_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Headline RC Business Manager", 'PrbOnPublic', '', false, false)]
    local procedure XHP_FF(var Log: Text)
    begin
        Log += 'S.XHP_FF|';
    end;
}
