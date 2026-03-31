reportextension 50100 repExt extends "IWX Archive License Plates"
{
    dataset
    {
        // Add changes to dataitems and columns here
        modify(diLPHeader)
        {
            // Add changes to dataitem here
            trigger OnBeforePreDataItem()
            begin
                if RanFromJobQue then begin
                    // diLPHeader.Reset();
                    diLPHeader.SetFilter(Status, '%1|%2|%3', diLPHeader.Status::" ", diLPHeader.Status::Shipped, diLPHeader.Status::Unbuilt);
                end
            end;
        }
    }

    requestpage
    {
        // Add changes to the requestpage here
        layout
        {
            addafter(fldDateFilter)
            {
                field(RanFromJobQue; RanFromJobQue)
                {
                    ApplicationArea = All;
                    Caption = 'Ran From Job Queue';
                }
            }
        }
    }

    var
        RanFromJobQue: Boolean;

}