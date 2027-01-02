codeunit 54132 "XB EVR3Manual"
{
    EventSubscriberInstance = Manual;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', false, false)]
    local procedure RC_FF(var Log: Text)
    begin
        Log += 'M.RC_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, false)]
    local procedure RC_TF(var Log: Text)
    begin
        Log += 'M.RC_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', false, true)]
    local procedure RC_FT(var Log: Text)
    begin
        Log += 'M.RC_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, true)]
    local procedure RC_TT(var Log: Text)
    begin
        Log += 'M.RC_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnBiz', '', false, false)]
    local procedure RC_Biz(var Log: Text)
    begin
        Log += 'M.RC_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', false, false)]
    local procedure CD_FF(var Log: Text)
    begin
        Log += 'M.CD_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, false)]
    local procedure CD_TF(var Log: Text)
    begin
        Log += 'M.CD_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', false, true)]
    local procedure CD_FT(var Log: Text)
    begin
        Log += 'M.CD_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, true)]
    local procedure CD_TT(var Log: Text)
    begin
        Log += 'M.CD_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnBiz', '', false, false)]
    local procedure CD_Biz(var Log: Text)
    begin
        Log += 'M.CD_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', false, false)]
    local procedure HP_FF(var Log: Text)
    begin
        Log += 'M.HP_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, false)]
    local procedure HP_TF(var Log: Text)
    begin
        Log += 'M.HP_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', false, true)]
    local procedure HP_FT(var Log: Text)
    begin
        Log += 'M.HP_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, true)]
    local procedure HP_TT(var Log: Text)
    begin
        Log += 'M.HP_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnBiz', '', false, false)]
    local procedure HP_Biz(var Log: Text)
    begin
        Log += 'M.HP_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Card", 'OnPublic', '', false, false)]
    local procedure Card_FF(var Log: Text)
    begin
        Log += 'M.Card_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Card", 'OnPublic', '', true, false)]
    local procedure Card_TF(var Log: Text)
    begin
        Log += 'M.Card_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Card", 'OnPublic', '', false, true)]
    local procedure Card_FT(var Log: Text)
    begin
        Log += 'M.Card_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Card", 'OnPublic', '', true, true)]
    local procedure Card_TT(var Log: Text)
    begin
        Log += 'M.Card_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3List", 'OnPublic', '', false, false)]
    local procedure List_FF(var Log: Text)
    begin
        Log += 'M.List_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3List", 'OnPublic', '', true, false)]
    local procedure List_TF(var Log: Text)
    begin
        Log += 'M.List_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3List", 'OnPublic', '', false, true)]
    local procedure List_FT(var Log: Text)
    begin
        Log += 'M.List_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3List", 'OnPublic', '', true, true)]
    local procedure List_TT(var Log: Text)
    begin
        Log += 'M.List_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnPublic', '', false, false)]
    local procedure Doc_FF(var Log: Text)
    begin
        Log += 'M.Doc_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnPublic', '', true, false)]
    local procedure Doc_TF(var Log: Text)
    begin
        Log += 'M.Doc_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnPublic', '', false, true)]
    local procedure Doc_FT(var Log: Text)
    begin
        Log += 'M.Doc_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnPublic', '', true, true)]
    local procedure Doc_TT(var Log: Text)
    begin
        Log += 'M.Doc_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnBiz', '', false, false)]
    local procedure Doc_Biz(var Log: Text)
    begin
        Log += 'M.Doc_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Part", 'OnPublic', '', false, false)]
    local procedure Part_FF(var Log: Text)
    begin
        Log += 'M.Part_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Part", 'OnPublic', '', true, false)]
    local procedure Part_TF(var Log: Text)
    begin
        Log += 'M.Part_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Part", 'OnPublic', '', false, true)]
    local procedure Part_FT(var Log: Text)
    begin
        Log += 'M.Part_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Part", 'OnPublic', '', true, true)]
    local procedure Part_TT(var Log: Text)
    begin
        Log += 'M.Part_TT|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR3Tab", 'OnPublic', '', false, false)]
    local procedure Tab_FF(var Log: Text)
    begin
        Log += 'M.Tab_FF|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR3Tab", 'OnPublic', '', true, false)]
    local procedure Tab_TF(var Log: Text)
    begin
        Log += 'M.Tab_TF|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR3Tab", 'OnPublic', '', false, true)]
    local procedure Tab_FT(var Log: Text)
    begin
        Log += 'M.Tab_FT|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR3Tab", 'OnPublic', '', true, true)]
    local procedure Tab_TT(var Log: Text)
    begin
        Log += 'M.Tab_TT|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR3Rep", 'OnPublic', '', false, false)]
    local procedure Rep_FF(var Log: Text)
    begin
        Log += 'M.Rep_FF|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR3Rep", 'OnPublic', '', true, false)]
    local procedure Rep_TF(var Log: Text)
    begin
        Log += 'M.Rep_TF|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR3Rep", 'OnPublic', '', false, true)]
    local procedure Rep_FT(var Log: Text)
    begin
        Log += 'M.Rep_FT|';
    end;

    [EventSubscriber(ObjectType::Report, Report::"XB EVR3Rep", 'OnPublic', '', true, true)]
    local procedure Rep_TT(var Log: Text)
    begin
        Log += 'M.Rep_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Business Manager Role Center", 'PrbOnPublic', '', false, false)]
    local procedure XRC_FF(var Log: Text)
    begin
        Log += 'M.XRC_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Check Availability", 'PrbOnPublic', '', false, false)]
    local procedure XCD_FF(var Log: Text)
    begin
        Log += 'M.XCD_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Headline RC Business Manager", 'PrbOnPublic', '', false, false)]
    local procedure XHP_FF(var Log: Text)
    begin
        Log += 'M.XHP_FF|';
    end;
}

codeunit 54134 "XB EVR3ManualSingle"
{
    EventSubscriberInstance = Manual;
    SingleInstance = true;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', false, false)]
    local procedure RC_FF(var Log: Text)
    begin
        Log += 'MS.RC_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, false)]
    local procedure RC_TF(var Log: Text)
    begin
        Log += 'MS.RC_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', false, true)]
    local procedure RC_FT(var Log: Text)
    begin
        Log += 'MS.RC_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnPublic', '', true, true)]
    local procedure RC_TT(var Log: Text)
    begin
        Log += 'MS.RC_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3RC", 'OnBiz', '', false, false)]
    local procedure RC_Biz(var Log: Text)
    begin
        Log += 'MS.RC_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', false, false)]
    local procedure CD_FF(var Log: Text)
    begin
        Log += 'MS.CD_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, false)]
    local procedure CD_TF(var Log: Text)
    begin
        Log += 'MS.CD_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', false, true)]
    local procedure CD_FT(var Log: Text)
    begin
        Log += 'MS.CD_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnPublic', '', true, true)]
    local procedure CD_TT(var Log: Text)
    begin
        Log += 'MS.CD_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3CD", 'OnBiz', '', false, false)]
    local procedure CD_Biz(var Log: Text)
    begin
        Log += 'MS.CD_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', false, false)]
    local procedure HP_FF(var Log: Text)
    begin
        Log += 'MS.HP_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, false)]
    local procedure HP_TF(var Log: Text)
    begin
        Log += 'MS.HP_TF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', false, true)]
    local procedure HP_FT(var Log: Text)
    begin
        Log += 'MS.HP_FT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnPublic', '', true, true)]
    local procedure HP_TT(var Log: Text)
    begin
        Log += 'MS.HP_TT|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3HP", 'OnBiz', '', false, false)]
    local procedure HP_Biz(var Log: Text)
    begin
        Log += 'MS.HP_Biz|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Card", 'OnPublic', '', false, false)]
    local procedure Card_FF(var Log: Text)
    begin
        Log += 'MS.Card_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3List", 'OnPublic', '', false, false)]
    local procedure List_FF(var Log: Text)
    begin
        Log += 'MS.List_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnPublic', '', false, false)]
    local procedure Doc_FF(var Log: Text)
    begin
        Log += 'MS.Doc_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"XB EVR3Doc", 'OnBiz', '', false, false)]
    local procedure Doc_Biz(var Log: Text)
    begin
        Log += 'MS.Doc_Biz|';
    end;

    [EventSubscriber(ObjectType::Table, Database::"XB EVR3Tab", 'OnPublic', '', false, false)]
    local procedure Tab_FF(var Log: Text)
    begin
        Log += 'MS.Tab_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Business Manager Role Center", 'PrbOnPublic', '', false, false)]
    local procedure XRC_FF(var Log: Text)
    begin
        Log += 'MS.XRC_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Check Availability", 'PrbOnPublic', '', false, false)]
    local procedure XCD_FF(var Log: Text)
    begin
        Log += 'MS.XCD_FF|';
    end;

    [EventSubscriber(ObjectType::Page, Page::"Headline RC Business Manager", 'PrbOnPublic', '', false, false)]
    local procedure XHP_FF(var Log: Text)
    begin
        Log += 'MS.XHP_FF|';
    end;
}
