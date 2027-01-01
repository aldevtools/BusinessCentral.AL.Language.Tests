// Reports with a caption of their own, and reports whose object name holds characters a file name may not hold.

report 60160 "PNT Cap R"
{
    Caption = 'Cap Only';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60161 "PNT Cap W"
{
    Caption = 'Cap Only';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60162 "PNT ML1 R"
{
    CaptionML = ENU = 'ML One';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60163 "PNT ML1 W"
{
    CaptionML = ENU = 'ML One';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60164 "PNT ML2 R"
{
    CaptionML = ENU = 'ML Enu', DEU = 'ML Deu';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60165 "PNT ML2 W"
{
    CaptionML = ENU = 'ML Enu', DEU = 'ML Deu';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60166 "PNT CapBad R"
{
    Caption = 'a/b\c:d*e?f"g<h>i|j&k.l';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60167 "PNT CapBad W"
{
    Caption = 'a/b\c:d*e?f"g<h>i|j&k.l';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60168 "PNT CapEnd R"
{
    Caption = ' Lead trail. ';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60169 "PNT CapEnd W"
{
    Caption = ' Lead trail. ';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60170 "PNT CapNone R"
{
    Caption = '';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60171 "PNT CapNone W"
{
    Caption = '';
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60172 "PNT A/B R"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60173 "PNT A/B W"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60174 "PNT C:D R"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60175 "PNT C:D W"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60176 "PNT E""F R"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60177 "PNT E""F W"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60178 "PNT G&H R"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60179 "PNT G&H W"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60180 "PNT I.J R"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60181 "PNT I.J W"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60182 "PNT K.R."
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60183 "PNT K.W."
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60184 "PNT SpR "
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60185 "PNT SpW "
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}

report 60186 "PNT \*?<>| R"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = RDLC; LayoutFile = 'PntL.rdlc'; } }
}

report 60187 "PNT \*?<>| W"
{
    DefaultRenderingLayout = Lay;
    dataset { dataitem(A; "PNT Row") { column(N; No) { } } }
    rendering { layout(Lay) { Type = Word; LayoutFile = 'PntW.docx'; } }
}
