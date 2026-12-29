// What Business Central showed per cell (BC 28.5), by distinct result.

codeunit 88647 "XA HXR Expected"
{
    procedure Get(Cell: Text): Text
    begin
        case Cell of
            'P_NoneB_None', 'P_NoneB_First', 'P_NoneB_Last', 'P_NoneB_Next',
            'P_NoneB_Prev', 'P_NoneB_Key', 'P_NoneB_Rec', 'P_NoneB_Empty',
            'P_NoneB_Modify', 'P_NoneB_Move', 'P_NoneB_Update', 'P_NoneM_None',
            'P_NoneM_First', 'P_NoneM_Last', 'P_NoneM_Next', 'P_NoneM_Prev',
            'P_NoneM_Key', 'P_NoneM_Rec', 'P_NoneM_Empty', 'P_NoneM_Modify',
            'P_NoneM_Move', 'P_NoneM_Update', 'E_NoneB_None', 'E_NoneB_First',
            'E_NoneB_Last', 'E_NoneB_Next', 'E_NoneB_Prev', 'E_NoneB_Key',
            'E_NoneB_Rec', 'E_NoneB_Empty', 'E_NoneB_Modify', 'E_NoneB_Move',
            'E_NoneB_Update', 'E_NoneM_None', 'E_NoneM_First', 'E_NoneM_Last',
            'E_NoneM_Next', 'E_NoneM_Prev', 'E_NoneM_Key', 'E_NoneM_Rec',
            'E_NoneM_Empty', 'E_NoneM_Modify', 'E_NoneM_Move', 'E_NoneM_Update',
            'S_NoneB_None', 'S_NoneB_First', 'S_NoneB_Last', 'S_NoneB_Next',
            'S_NoneB_Prev', 'S_NoneB_Key', 'S_NoneB_Rec', 'S_NoneB_Empty',
            'S_NoneB_Modify', 'S_NoneB_Move', 'S_NoneB_Update', 'S_NoneM_None',
            'S_NoneM_First', 'S_NoneM_Last', 'S_NoneM_Next', 'S_NoneM_Prev',
            'S_NoneM_Key', 'S_NoneM_Rec', 'S_NoneM_Empty', 'S_NoneM_Modify',
            'S_NoneM_Move', 'S_NoneM_Update':
                exit('EX>10:10 20 30* 40 50 60* ');
            'P_NoneB_Show', 'P_NoneM_Show', 'E_NoneB_Show', 'E_NoneM_Show',
            'S_NoneB_Show', 'S_NoneM_Show':
                exit('EXS30>10:10 20 30* 40 50 60* ');
            'P_InsFrontB_None', 'P_InsFrontB_First', 'P_InsFrontB_Last', 'P_InsFrontB_Next',
            'P_InsFrontB_Prev', 'P_InsFrontB_Key', 'P_InsFrontB_Rec', 'P_InsFrontB_Empty',
            'P_InsFrontB_Modify', 'P_InsFrontB_Move', 'P_InsFrontB_Update', 'P_InsFrontM_None',
            'P_InsFrontM_First', 'P_InsFrontM_Last', 'P_InsFrontM_Next', 'P_InsFrontM_Prev',
            'P_InsFrontM_Key', 'P_InsFrontM_Rec', 'P_InsFrontM_Empty', 'P_InsFrontM_Modify',
            'P_InsFrontM_Move', 'P_InsFrontM_Update', 'E_InsFrontB_None', 'E_InsFrontB_First',
            'E_InsFrontB_Last', 'E_InsFrontB_Next', 'E_InsFrontB_Prev', 'E_InsFrontB_Key',
            'E_InsFrontB_Rec', 'E_InsFrontB_Empty', 'E_InsFrontB_Modify', 'E_InsFrontB_Move',
            'E_InsFrontB_Update', 'E_InsFrontM_None', 'E_InsFrontM_First', 'E_InsFrontM_Last',
            'E_InsFrontM_Next', 'E_InsFrontM_Prev', 'E_InsFrontM_Key', 'E_InsFrontM_Rec',
            'E_InsFrontM_Empty', 'E_InsFrontM_Modify', 'E_InsFrontM_Move', 'E_InsFrontM_Update',
            'S_InsFrontB_None', 'S_InsFrontB_First', 'S_InsFrontB_Last', 'S_InsFrontB_Next',
            'S_InsFrontB_Prev', 'S_InsFrontB_Key', 'S_InsFrontB_Rec', 'S_InsFrontB_Empty',
            'S_InsFrontB_Modify', 'S_InsFrontB_Move', 'S_InsFrontB_Update', 'S_InsFrontM_None',
            'S_InsFrontM_First', 'S_InsFrontM_Last', 'S_InsFrontM_Next', 'S_InsFrontM_Prev',
            'S_InsFrontM_Key', 'S_InsFrontM_Rec', 'S_InsFrontM_Empty', 'S_InsFrontM_Modify',
            'S_InsFrontM_Move', 'S_InsFrontM_Update':
                exit('EX>5*:5* 10 20 30* 40 50 60* ');
            'P_InsFrontB_Show', 'P_InsFrontM_Show', 'E_InsFrontB_Show', 'E_InsFrontM_Show',
            'S_InsFrontB_Show', 'S_InsFrontM_Show':
                exit('EXS30>5*:5* 10 20 30* 40 50 60* ');
            'P_InsBeforeB_None', 'P_InsBeforeB_First', 'P_InsBeforeB_Last', 'P_InsBeforeB_Next',
            'P_InsBeforeB_Prev', 'P_InsBeforeB_Key', 'P_InsBeforeB_Rec', 'P_InsBeforeB_Empty',
            'P_InsBeforeB_Modify', 'P_InsBeforeB_Move', 'P_InsBeforeB_Update', 'P_InsBeforeM_None',
            'P_InsBeforeM_First', 'P_InsBeforeM_Last', 'P_InsBeforeM_Next', 'P_InsBeforeM_Prev',
            'P_InsBeforeM_Key', 'P_InsBeforeM_Rec', 'P_InsBeforeM_Empty', 'P_InsBeforeM_Modify',
            'P_InsBeforeM_Move', 'P_InsBeforeM_Update', 'E_InsBeforeB_None', 'E_InsBeforeB_First',
            'E_InsBeforeB_Last', 'E_InsBeforeB_Next', 'E_InsBeforeB_Prev', 'E_InsBeforeB_Key',
            'E_InsBeforeB_Rec', 'E_InsBeforeB_Empty', 'E_InsBeforeB_Modify', 'E_InsBeforeB_Move',
            'E_InsBeforeB_Update', 'E_InsBeforeM_None', 'E_InsBeforeM_First', 'E_InsBeforeM_Last',
            'E_InsBeforeM_Next', 'E_InsBeforeM_Prev', 'E_InsBeforeM_Key', 'E_InsBeforeM_Rec',
            'E_InsBeforeM_Empty', 'E_InsBeforeM_Modify', 'E_InsBeforeM_Move', 'E_InsBeforeM_Update',
            'S_InsBeforeB_None', 'S_InsBeforeB_First', 'S_InsBeforeB_Last', 'S_InsBeforeB_Next',
            'S_InsBeforeB_Prev', 'S_InsBeforeB_Key', 'S_InsBeforeB_Rec', 'S_InsBeforeB_Empty',
            'S_InsBeforeB_Modify', 'S_InsBeforeB_Move', 'S_InsBeforeB_Update', 'S_InsBeforeM_None',
            'S_InsBeforeM_First', 'S_InsBeforeM_Last', 'S_InsBeforeM_Next', 'S_InsBeforeM_Prev',
            'S_InsBeforeM_Key', 'S_InsBeforeM_Rec', 'S_InsBeforeM_Empty', 'S_InsBeforeM_Modify',
            'S_InsBeforeM_Move', 'S_InsBeforeM_Update':
                exit('EX>10:10 20 25* 30* 40 50 60* ');
            'P_InsBeforeB_Show', 'P_InsBeforeM_Show', 'E_InsBeforeB_Show', 'E_InsBeforeM_Show',
            'S_InsBeforeB_Show', 'S_InsBeforeM_Show':
                exit('EXS30>10:10 20 25* 30* 40 50 60* ');
            'P_InsAfterB_None', 'P_InsAfterB_First', 'P_InsAfterB_Last', 'P_InsAfterB_Next',
            'P_InsAfterB_Prev', 'P_InsAfterB_Key', 'P_InsAfterB_Rec', 'P_InsAfterB_Empty',
            'P_InsAfterB_Modify', 'P_InsAfterB_Move', 'P_InsAfterB_Update', 'P_InsAfterM_None',
            'P_InsAfterM_First', 'P_InsAfterM_Last', 'P_InsAfterM_Next', 'P_InsAfterM_Prev',
            'P_InsAfterM_Key', 'P_InsAfterM_Rec', 'P_InsAfterM_Empty', 'P_InsAfterM_Modify',
            'P_InsAfterM_Move', 'P_InsAfterM_Update', 'E_InsAfterB_None', 'E_InsAfterB_First',
            'E_InsAfterB_Last', 'E_InsAfterB_Next', 'E_InsAfterB_Prev', 'E_InsAfterB_Key',
            'E_InsAfterB_Rec', 'E_InsAfterB_Empty', 'E_InsAfterB_Modify', 'E_InsAfterB_Move',
            'E_InsAfterB_Update', 'E_InsAfterM_None', 'E_InsAfterM_First', 'E_InsAfterM_Last',
            'E_InsAfterM_Next', 'E_InsAfterM_Prev', 'E_InsAfterM_Key', 'E_InsAfterM_Rec',
            'E_InsAfterM_Empty', 'E_InsAfterM_Modify', 'E_InsAfterM_Move', 'E_InsAfterM_Update',
            'S_InsAfterB_None', 'S_InsAfterB_First', 'S_InsAfterB_Last', 'S_InsAfterB_Next',
            'S_InsAfterB_Prev', 'S_InsAfterB_Key', 'S_InsAfterB_Rec', 'S_InsAfterB_Empty',
            'S_InsAfterB_Modify', 'S_InsAfterB_Move', 'S_InsAfterB_Update', 'S_InsAfterM_None',
            'S_InsAfterM_First', 'S_InsAfterM_Last', 'S_InsAfterM_Next', 'S_InsAfterM_Prev',
            'S_InsAfterM_Key', 'S_InsAfterM_Rec', 'S_InsAfterM_Empty', 'S_InsAfterM_Modify',
            'S_InsAfterM_Move', 'S_InsAfterM_Update':
                exit('EX>10:10 20 30* 40 45* 50 60* ');
            'P_InsAfterB_Show', 'P_InsAfterM_Show', 'E_InsAfterB_Show', 'E_InsAfterM_Show',
            'S_InsAfterB_Show', 'S_InsAfterM_Show':
                exit('EXS30>10:10 20 30* 40 45* 50 60* ');
            'P_InsEndB_None', 'P_InsEndB_First', 'P_InsEndB_Last', 'P_InsEndB_Next',
            'P_InsEndB_Prev', 'P_InsEndB_Key', 'P_InsEndB_Rec', 'P_InsEndB_Empty',
            'P_InsEndB_Modify', 'P_InsEndB_Move', 'P_InsEndB_Update', 'P_InsEndM_None',
            'P_InsEndM_First', 'P_InsEndM_Last', 'P_InsEndM_Next', 'P_InsEndM_Prev',
            'P_InsEndM_Key', 'P_InsEndM_Rec', 'P_InsEndM_Empty', 'P_InsEndM_Modify',
            'P_InsEndM_Move', 'P_InsEndM_Update', 'E_InsEndB_None', 'E_InsEndB_First',
            'E_InsEndB_Last', 'E_InsEndB_Next', 'E_InsEndB_Prev', 'E_InsEndB_Key',
            'E_InsEndB_Rec', 'E_InsEndB_Empty', 'E_InsEndB_Modify', 'E_InsEndB_Move',
            'E_InsEndB_Update', 'E_InsEndM_None', 'E_InsEndM_First', 'E_InsEndM_Last',
            'E_InsEndM_Next', 'E_InsEndM_Prev', 'E_InsEndM_Key', 'E_InsEndM_Rec',
            'E_InsEndM_Empty', 'E_InsEndM_Modify', 'E_InsEndM_Move', 'E_InsEndM_Update',
            'S_InsEndB_None', 'S_InsEndB_First', 'S_InsEndB_Last', 'S_InsEndB_Next',
            'S_InsEndB_Prev', 'S_InsEndB_Key', 'S_InsEndB_Rec', 'S_InsEndB_Empty',
            'S_InsEndB_Modify', 'S_InsEndB_Move', 'S_InsEndB_Update', 'S_InsEndM_None',
            'S_InsEndM_First', 'S_InsEndM_Last', 'S_InsEndM_Next', 'S_InsEndM_Prev',
            'S_InsEndM_Key', 'S_InsEndM_Rec', 'S_InsEndM_Empty', 'S_InsEndM_Modify',
            'S_InsEndM_Move', 'S_InsEndM_Update':
                exit('EX>10:10 20 30* 40 50 60* 70* ');
            'P_InsEndB_Show', 'P_InsEndM_Show', 'E_InsEndB_Show', 'E_InsEndM_Show',
            'S_InsEndB_Show', 'S_InsEndM_Show':
                exit('EXS30>10:10 20 30* 40 50 60* 70* ');
            'P_DelFirstB_None', 'P_DelFirstB_First', 'P_DelFirstB_Last', 'P_DelFirstB_Next',
            'P_DelFirstB_Prev', 'P_DelFirstB_Key', 'P_DelFirstB_Rec', 'P_DelFirstB_Empty',
            'P_DelFirstB_Modify', 'P_DelFirstB_Move', 'P_DelFirstB_Update', 'P_DelFirstM_None',
            'P_DelFirstM_First', 'P_DelFirstM_Last', 'P_DelFirstM_Next', 'P_DelFirstM_Prev',
            'P_DelFirstM_Key', 'P_DelFirstM_Rec', 'P_DelFirstM_Empty', 'P_DelFirstM_Modify',
            'P_DelFirstM_Move', 'P_DelFirstM_Update', 'E_DelFirstB_None', 'E_DelFirstB_First',
            'E_DelFirstB_Last', 'E_DelFirstB_Next', 'E_DelFirstB_Prev', 'E_DelFirstB_Key',
            'E_DelFirstB_Rec', 'E_DelFirstB_Empty', 'E_DelFirstB_Modify', 'E_DelFirstB_Move',
            'E_DelFirstB_Update', 'E_DelFirstM_None', 'E_DelFirstM_First', 'E_DelFirstM_Last',
            'E_DelFirstM_Next', 'E_DelFirstM_Prev', 'E_DelFirstM_Key', 'E_DelFirstM_Rec',
            'E_DelFirstM_Empty', 'E_DelFirstM_Modify', 'E_DelFirstM_Move', 'E_DelFirstM_Update',
            'S_DelFirstB_None', 'S_DelFirstB_First', 'S_DelFirstB_Last', 'S_DelFirstB_Next',
            'S_DelFirstB_Prev', 'S_DelFirstB_Key', 'S_DelFirstB_Rec', 'S_DelFirstB_Empty',
            'S_DelFirstB_Modify', 'S_DelFirstB_Move', 'S_DelFirstB_Update', 'S_DelFirstM_None',
            'S_DelFirstM_First', 'S_DelFirstM_Last', 'S_DelFirstM_Next', 'S_DelFirstM_Prev',
            'S_DelFirstM_Key', 'S_DelFirstM_Rec', 'S_DelFirstM_Empty', 'S_DelFirstM_Modify',
            'S_DelFirstM_Move', 'S_DelFirstM_Update':
                exit('EX>20:20 30* 40 50 60* ');
            'P_DelFirstB_Show', 'P_DelFirstM_Show', 'E_DelFirstB_Show', 'E_DelFirstM_Show',
            'S_DelFirstB_Show', 'S_DelFirstM_Show':
                exit('EXS30>20:20 30* 40 50 60* ');
            'P_DelMidB_None', 'P_DelMidB_First', 'P_DelMidB_Last', 'P_DelMidB_Next',
            'P_DelMidB_Prev', 'P_DelMidB_Key', 'P_DelMidB_Rec', 'P_DelMidB_Empty',
            'P_DelMidB_Modify', 'P_DelMidB_Move', 'P_DelMidB_Update', 'P_DelMidM_None',
            'P_DelMidM_First', 'P_DelMidM_Last', 'P_DelMidM_Next', 'P_DelMidM_Prev',
            'P_DelMidM_Key', 'P_DelMidM_Rec', 'P_DelMidM_Empty', 'P_DelMidM_Modify',
            'P_DelMidM_Move', 'P_DelMidM_Update', 'E_DelMidB_None', 'E_DelMidB_First',
            'E_DelMidB_Last', 'E_DelMidB_Next', 'E_DelMidB_Prev', 'E_DelMidB_Key',
            'E_DelMidB_Rec', 'E_DelMidB_Empty', 'E_DelMidB_Modify', 'E_DelMidB_Move',
            'E_DelMidB_Update', 'E_DelMidM_None', 'E_DelMidM_First', 'E_DelMidM_Last',
            'E_DelMidM_Next', 'E_DelMidM_Prev', 'E_DelMidM_Key', 'E_DelMidM_Rec',
            'E_DelMidM_Empty', 'E_DelMidM_Modify', 'E_DelMidM_Move', 'E_DelMidM_Update',
            'S_DelMidB_None', 'S_DelMidB_First', 'S_DelMidB_Last', 'S_DelMidB_Next',
            'S_DelMidB_Prev', 'S_DelMidB_Key', 'S_DelMidB_Rec', 'S_DelMidB_Empty',
            'S_DelMidB_Modify', 'S_DelMidB_Move', 'S_DelMidB_Update', 'S_DelMidM_None',
            'S_DelMidM_First', 'S_DelMidM_Last', 'S_DelMidM_Next', 'S_DelMidM_Prev',
            'S_DelMidM_Key', 'S_DelMidM_Rec', 'S_DelMidM_Empty', 'S_DelMidM_Modify',
            'S_DelMidM_Move', 'S_DelMidM_Update':
                exit('EX>10:10 20 30* 50 60* ');
            'P_DelMidB_Show', 'P_DelMidM_Show', 'E_DelMidB_Show', 'E_DelMidM_Show',
            'S_DelMidB_Show', 'S_DelMidM_Show':
                exit('EXS30>10:10 20 30* 50 60* ');
            'P_DelLastB_None', 'P_DelLastB_First', 'P_DelLastB_Last', 'P_DelLastB_Next',
            'P_DelLastB_Prev', 'P_DelLastB_Key', 'P_DelLastB_Rec', 'P_DelLastB_Empty',
            'P_DelLastB_Modify', 'P_DelLastB_Move', 'P_DelLastB_Update', 'P_DelLastM_None',
            'P_DelLastM_First', 'P_DelLastM_Last', 'P_DelLastM_Next', 'P_DelLastM_Prev',
            'P_DelLastM_Key', 'P_DelLastM_Rec', 'P_DelLastM_Empty', 'P_DelLastM_Modify',
            'P_DelLastM_Move', 'P_DelLastM_Update', 'E_DelLastB_None', 'E_DelLastB_First',
            'E_DelLastB_Last', 'E_DelLastB_Next', 'E_DelLastB_Prev', 'E_DelLastB_Key',
            'E_DelLastB_Rec', 'E_DelLastB_Empty', 'E_DelLastB_Modify', 'E_DelLastB_Move',
            'E_DelLastB_Update', 'E_DelLastM_None', 'E_DelLastM_First', 'E_DelLastM_Last',
            'E_DelLastM_Next', 'E_DelLastM_Prev', 'E_DelLastM_Key', 'E_DelLastM_Rec',
            'E_DelLastM_Empty', 'E_DelLastM_Modify', 'E_DelLastM_Move', 'E_DelLastM_Update',
            'S_DelLastB_None', 'S_DelLastB_First', 'S_DelLastB_Last', 'S_DelLastB_Next',
            'S_DelLastB_Prev', 'S_DelLastB_Key', 'S_DelLastB_Rec', 'S_DelLastB_Empty',
            'S_DelLastB_Modify', 'S_DelLastB_Move', 'S_DelLastB_Update', 'S_DelLastM_None',
            'S_DelLastM_First', 'S_DelLastM_Last', 'S_DelLastM_Next', 'S_DelLastM_Prev',
            'S_DelLastM_Key', 'S_DelLastM_Rec', 'S_DelLastM_Empty', 'S_DelLastM_Modify',
            'S_DelLastM_Move', 'S_DelLastM_Update':
                exit('EX>10:10 20 30* 40 50 ');
            'P_DelLastB_Show', 'P_DelLastM_Show', 'E_DelLastB_Show', 'E_DelLastM_Show',
            'S_DelLastB_Show', 'S_DelLastM_Show':
                exit('EXS30>10:10 20 30* 40 50 ');
            'P_DelOwnS_None', 'P_DelOwnS_First', 'P_DelOwnS_Last', 'P_DelOwnS_Next',
            'P_DelOwnS_Prev', 'P_DelOwnS_Key', 'P_DelOwnS_Rec', 'P_DelOwnS_Empty',
            'P_DelOwnS_Move', 'P_DelOwnS_Update', 'P_DelOwnM_None', 'P_DelOwnM_First',
            'P_DelOwnM_Last', 'P_DelOwnM_Next', 'P_DelOwnM_Prev', 'P_DelOwnM_Key',
            'P_DelOwnM_Rec', 'P_DelOwnM_Empty', 'P_DelOwnM_Move', 'P_DelOwnM_Update',
            'E_DelOwnS_None', 'E_DelOwnS_First', 'E_DelOwnS_Last', 'E_DelOwnS_Next',
            'E_DelOwnS_Prev', 'E_DelOwnS_Key', 'E_DelOwnS_Rec', 'E_DelOwnS_Empty',
            'E_DelOwnS_Move', 'E_DelOwnS_Update', 'E_DelOwnM_None', 'E_DelOwnM_First',
            'E_DelOwnM_Last', 'E_DelOwnM_Next', 'E_DelOwnM_Prev', 'E_DelOwnM_Key',
            'E_DelOwnM_Rec', 'E_DelOwnM_Empty', 'E_DelOwnM_Move', 'E_DelOwnM_Update',
            'S_DelOwnS_None', 'S_DelOwnS_First', 'S_DelOwnS_Last', 'S_DelOwnS_Next',
            'S_DelOwnS_Prev', 'S_DelOwnS_Key', 'S_DelOwnS_Rec', 'S_DelOwnS_Empty',
            'S_DelOwnS_Move', 'S_DelOwnS_Update', 'S_DelOwnM_None', 'S_DelOwnM_First',
            'S_DelOwnM_Last', 'S_DelOwnM_Next', 'S_DelOwnM_Prev', 'S_DelOwnM_Key',
            'S_DelOwnM_Rec', 'S_DelOwnM_Empty', 'S_DelOwnM_Move', 'S_DelOwnM_Update':
                exit('EX>10:10 20 40 50 60* ');
            'P_DelOwnS_Show', 'P_DelOwnM_Show', 'E_DelOwnS_Show', 'E_DelOwnM_Show',
            'S_DelOwnS_Show', 'S_DelOwnM_Show':
                exit('EXS30>10:10 20 40 50 60* ');
            'P_DelOwnS_Modify', 'P_DelOwnM_Modify', 'E_DelOwnS_Modify', 'E_DelOwnM_Modify',
            'S_DelOwnS_Modify', 'S_DelOwnM_Modify':
                exit('!EX>10:10 20 40 50 60* ');
            'P_ReplB_None', 'P_ReplB_First', 'P_ReplB_Last', 'P_ReplB_Next',
            'P_ReplB_Prev', 'P_ReplB_Empty', 'P_ReplB_Modify', 'P_ReplB_Move',
            'P_ReplB_Update', 'P_ReplM_None', 'P_ReplM_First', 'P_ReplM_Last',
            'P_ReplM_Next', 'P_ReplM_Prev', 'P_ReplM_Empty', 'P_ReplM_Modify',
            'P_ReplM_Move', 'P_ReplM_Update', 'E_ReplB_None', 'E_ReplB_First',
            'E_ReplB_Last', 'E_ReplB_Next', 'E_ReplB_Prev', 'E_ReplB_Empty',
            'E_ReplB_Modify', 'E_ReplB_Move', 'E_ReplB_Update', 'E_ReplM_None',
            'E_ReplM_First', 'E_ReplM_Last', 'E_ReplM_Next', 'E_ReplM_Prev',
            'E_ReplM_Empty', 'E_ReplM_Modify', 'E_ReplM_Move', 'E_ReplM_Update',
            'S_ReplB_None', 'S_ReplB_First', 'S_ReplB_Last', 'S_ReplB_Next',
            'S_ReplB_Prev', 'S_ReplB_Empty', 'S_ReplB_Modify', 'S_ReplB_Move',
            'S_ReplB_Update', 'S_ReplM_None', 'S_ReplM_First', 'S_ReplM_Last',
            'S_ReplM_Next', 'S_ReplM_Prev', 'S_ReplM_Empty', 'S_ReplM_Modify',
            'S_ReplM_Move', 'S_ReplM_Update':
                exit('EX>15*:15* 30* 35* 55* ');
            'P_ReplB_Key', 'P_ReplB_Rec', 'P_ReplM_Key', 'P_ReplM_Rec',
            'E_ReplB_Key', 'E_ReplB_Rec', 'E_ReplM_Key', 'E_ReplM_Rec',
            'S_ReplB_Key', 'S_ReplB_Rec', 'S_ReplM_Key', 'S_ReplM_Rec':
                exit('nEX>15*:15* 30* 35* 55* ');
            'P_ReplB_Show', 'P_ReplM_Show', 'E_ReplB_Show', 'E_ReplM_Show',
            'S_ReplB_Show', 'S_ReplM_Show':
                exit('EXS30>15*:15* 30* 35* 55* ');
        end;
    end;
}
