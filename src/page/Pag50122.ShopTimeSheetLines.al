page 50122 "Shop Time Sheet Lines"
{
    PageType = ListPart;
    ApplicationArea = All;
    UsageCategory = None;
    SourceTable = "Shop Time Sheet Line";
    Caption = 'Shop Floor Time Sheet Lines';

    layout
    {
        area(Content)
        {
            repeater(Group)
            {
                field("Time Type"; Rec."Time Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of time entry.';
                    editable = LineEditable;
                }
                field("Start Time"; Rec."Start Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the time period started.';
                }
                field("End Time"; Rec."End Time")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the time period ended.';
                }
                field(min; Rec.min)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the duration in min.';
                }
                field(Description; Rec.Description)
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies an optional description.';
                }
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        myInt: Integer;
    begin
        if rec."Time Type" = rec."Time Type"::Setup then
            LineEditable := true
        else
            LineEditable := false;



    end;

    var
        LineEditable: Boolean;
}
