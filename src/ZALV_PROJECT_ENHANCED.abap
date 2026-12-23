**&---------------------------------------------------------------------*
**& Report ZALV_PROJECT2
**&---------------------------------------------------------------------*
**&
**&---------------------------------------------------------------------*
REPORT ZALV_PROJECT2.


TYPE-POOLS: slis.

*---------------------------------------------------------------------*
* 1. TYPES
*---------------------------------------------------------------------*
TYPES: BEGIN OF lty_vbak,
         vbeln TYPE vbeln_va,
         erdat TYPE erdat,
         erzet TYPE erzet,
         ernam TYPE ernam,
         vbtyp TYPE vbtyp,
         kunnr TYPE kunnr,
         name1 TYPE kna1-name1,
         vkorg TYPE vkorg,
         vtweg TYPE vtweg,
         spart TYPE spart,
         waerk TYPE waerk,
       END OF lty_vbak.

TYPES: BEGIN OF lty_vbap,
         vbeln  TYPE vbeln_va,
         posnr  TYPE posnr_va,
         matnr  TYPE matnr,
         maktx  TYPE maktx,
         kwmeng TYPE kwmeng,
         vrkme  TYPE vrkme,
         netpr  TYPE netpr,
         netwr  TYPE netwr,
         waerk  TYPE waerk,
       END OF lty_vbap.

TYPES: BEGIN OF lty_kna1,
         kunnr TYPE kunnr,
         name1 TYPE kna1-name1,
       END OF lty_kna1.

TYPES: BEGIN OF lty_makt,
         matnr TYPE matnr,
         spras TYPE spras,
         maktx TYPE maktx,
       END OF lty_makt.

TYPES: BEGIN OF lty_final,
         vbeln  TYPE vbeln_va,
         erdat  TYPE erdat,
         erzet  TYPE erzet,
         ernam  TYPE ernam,
         vbtyp  TYPE vbtyp,
         kunnr  TYPE kunnr,
         name1  TYPE name1_gp,
         vkorg  TYPE vkorg,
         vtweg  TYPE vtweg,
         spart  TYPE spart,
         posnr  TYPE posnr_va,
         matnr  TYPE matnr,
         maktx  TYPE maktx,
         kwmeng TYPE kwmeng,
         vrkme  TYPE vrkme,
         netpr  TYPE netpr,
         netwr  TYPE netwr,
         waerk  TYPE waerk,
       END OF lty_final.

TYPES: BEGIN OF lty_currency_total,
         waerk TYPE waerk,
         netwr TYPE netwr,
       END OF lty_currency_total.

*---------------------------------------------------------------------*
* 2. DATA DECLARATIONS
*---------------------------------------------------------------------*
DATA: lt_vbak TYPE STANDARD TABLE OF lty_vbak,
      lwa_vbak TYPE lty_vbak,
      lt_vbap TYPE STANDARD TABLE OF lty_vbap,
      lwa_vbap TYPE lty_vbap,
      lt_kna1 TYPE STANDARD TABLE OF lty_kna1,
      lwa_kna1 TYPE lty_kna1,
      lt_makt TYPE STANDARD TABLE OF lty_makt,
      lwa_makt TYPE lty_makt,
      lt_final TYPE STANDARD TABLE OF lty_final,
      lwa_final TYPE lty_final.

DATA: lt_fieldcat TYPE slis_t_fieldcat_alv,
      lwa_fieldcat TYPE slis_fieldcat_alv,
      lt_fieldcat_vbak TYPE slis_t_fieldcat_alv,
      lwa_fieldcat_vbak TYPE slis_fieldcat_alv,
      lt_fieldcat_vbap TYPE slis_t_fieldcat_alv,
      lwa_fieldcat_vbap TYPE slis_fieldcat_alv.

DATA: lwa_layout TYPE slis_layout_alv,
      lwa_layout_vbak TYPE slis_layout_alv,
      lwa_layout_vbap TYPE slis_layout_alv,
      lwa_variant TYPE disvariant,
      lt_sort TYPE slis_t_sortinfo_alv,
      lwa_sort TYPE slis_sortinfo_alv,
      ls_keyinfo TYPE slis_keyinfo_alv.

DATA: lt_list TYPE slis_t_listheader,
      lwa_list TYPE slis_listheader,
      lv_lines TYPE char10,
      lv_amount TYPE char30,
      lv_info TYPE char60.

DATA: lt_events TYPE slis_t_event,
      lwa_event TYPE slis_alv_event.

DATA: lt_currency_total TYPE STANDARD TABLE OF lty_currency_total,
      lwa_currency_total TYPE lty_currency_total.

*---------------------------------------------------------------------*
* 3. SELECTION SCREEN
*---------------------------------------------------------------------*
SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
  SELECT-OPTIONS:
    s_vbeln FOR lwa_vbak-vbeln,
    s_erdat FOR lwa_vbak-erdat,
    s_ernam FOR lwa_vbak-ernam,
    s_kunnr FOR lwa_vbak-kunnr,
    s_matnr FOR lwa_vbap-matnr.
SELECTION-SCREEN END OF BLOCK b1.

SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-002.
  PARAMETERS:
    p_list  RADIOBUTTON GROUP g1 DEFAULT 'X',
    p_grid  RADIOBUTTON GROUP g1,
    p_hier  RADIOBUTTON GROUP g1,
    p_block RADIOBUTTON GROUP g1.
SELECTION-SCREEN END OF BLOCK b2.

*---------------------------------------------------------------------*
* 4. MAIN PROCESS
*---------------------------------------------------------------------*
START-OF-SELECTION.

  PERFORM get_data.

  IF lt_vbak IS INITIAL.
    MESSAGE 'No sales orders found for the selected criteria' TYPE 'I'.
    RETURN.
  ENDIF.

  PERFORM enrich_data.
  PERFORM prepare_final_data.

  IF lt_final IS INITIAL.
    MESSAGE 'No sales order items found for the selected criteria' TYPE 'I'.
    RETURN.
  ENDIF.

  PERFORM calculate_currency_totals.

  IF p_list = 'X'.
    PERFORM build_final_fieldcat.
    PERFORM build_sort.
    PERFORM display_list_alv.

  ELSEIF p_grid = 'X'.
    PERFORM build_final_fieldcat.
    PERFORM build_sort.
    PERFORM display_grid_alv.

  ELSEIF p_hier = 'X'.
    PERFORM build_hier_fieldcat.
    PERFORM display_hier_alv.

  ELSEIF p_block = 'X'.
    PERFORM build_block_fieldcats.
    PERFORM display_block_alv.
  ENDIF.

*---------------------------------------------------------------------*
* 5. FETCH SALES ORDER HEADER AND ITEM DATA
*---------------------------------------------------------------------*
FORM get_data.

  CLEAR: lt_vbak, lt_vbap, lt_kna1, lt_makt, lt_final.

  SELECT vbeln erdat erzet ernam vbtyp kunnr
         vkorg vtweg spart waerk
    FROM vbak
    INTO CORRESPONDING FIELDS OF TABLE lt_vbak
    WHERE vbeln IN s_vbeln
      AND erdat IN s_erdat
      AND ernam IN s_ernam
      AND kunnr IN s_kunnr.

  IF lt_vbak IS INITIAL.
    RETURN.
  ENDIF.

  SORT lt_vbak BY vbeln.

  SELECT vbeln posnr matnr kwmeng vrkme netpr netwr
    FROM vbap
    INTO CORRESPONDING FIELDS OF TABLE lt_vbap
    FOR ALL ENTRIES IN lt_vbak
    WHERE vbeln = lt_vbak-vbeln
      AND matnr IN s_matnr.

  SORT lt_vbap BY vbeln posnr.

ENDFORM.

*---------------------------------------------------------------------*
* 6. ENRICH DATA WITH CUSTOMER AND MATERIAL DESCRIPTIONS
*---------------------------------------------------------------------*
FORM enrich_data.

  DATA: lv_tabix TYPE sy-tabix.

  IF lt_vbak IS NOT INITIAL.
    SELECT kunnr name1
      FROM kna1
      INTO TABLE lt_kna1
      FOR ALL ENTRIES IN lt_vbak
      WHERE kunnr = lt_vbak-kunnr.
  ENDIF.

  IF lt_vbap IS NOT INITIAL.
    SELECT matnr spras maktx
      FROM makt
      INTO TABLE lt_makt
      FOR ALL ENTRIES IN lt_vbap
      WHERE matnr = lt_vbap-matnr
        AND spras = sy-langu.
  ENDIF.

  SORT lt_kna1 BY kunnr.
  SORT lt_makt BY matnr spras.

  LOOP AT lt_vbak INTO lwa_vbak.
    lv_tabix = sy-tabix.

    READ TABLE lt_kna1 INTO lwa_kna1
      WITH KEY kunnr = lwa_vbak-kunnr
      BINARY SEARCH.

    IF sy-subrc = 0.
      lwa_vbak-name1 = lwa_kna1-name1.
      MODIFY lt_vbak FROM lwa_vbak INDEX lv_tabix.
    ENDIF.
  ENDLOOP.

  LOOP AT lt_vbap INTO lwa_vbap.
    lv_tabix = sy-tabix.

    READ TABLE lt_makt INTO lwa_makt
      WITH KEY matnr = lwa_vbap-matnr
               spras = sy-langu
      BINARY SEARCH.

    IF sy-subrc = 0.
      lwa_vbap-maktx = lwa_makt-maktx.
    ENDIF.

    READ TABLE lt_vbak INTO lwa_vbak
      WITH KEY vbeln = lwa_vbap-vbeln
      BINARY SEARCH.

    IF sy-subrc = 0.
      lwa_vbap-waerk = lwa_vbak-waerk.
    ENDIF.

    MODIFY lt_vbap FROM lwa_vbap INDEX lv_tabix.
  ENDLOOP.

ENDFORM.

*---------------------------------------------------------------------*
* 7. PREPARE FLAT DATA FOR LIST AND GRID ALV
*---------------------------------------------------------------------*
FORM prepare_final_data.

  DATA: lv_tabix TYPE sy-tabix.

  CLEAR lt_final.

  LOOP AT lt_vbak INTO lwa_vbak.

    LOOP AT lt_vbap INTO lwa_vbap
      WHERE vbeln = lwa_vbak-vbeln.

      CLEAR lwa_final.

      MOVE-CORRESPONDING lwa_vbak TO lwa_final.
      MOVE-CORRESPONDING lwa_vbap TO lwa_final.

      APPEND lwa_final TO lt_final.

    ENDLOOP.

  ENDLOOP.

  SORT lt_final BY waerk vbeln posnr.

ENDFORM.

*---------------------------------------------------------------------*
* 8. CALCULATE NET VALUE TOTALS PER CURRENCY
*---------------------------------------------------------------------*
FORM calculate_currency_totals.

  CLEAR lt_currency_total.

  LOOP AT lt_final INTO lwa_final.
    CLEAR lwa_currency_total.
    lwa_currency_total-waerk = lwa_final-waerk.
    lwa_currency_total-netwr = lwa_final-netwr.
    COLLECT lwa_currency_total INTO lt_currency_total.
  ENDLOOP.

  SORT lt_currency_total BY waerk.

ENDFORM.

*---------------------------------------------------------------------*
* 9. FIELD CATALOG FOR LIST AND GRID ALV
*---------------------------------------------------------------------*
FORM build_final_fieldcat.

  CLEAR lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 1.
  lwa_fieldcat-fieldname = 'VBELN'.
  lwa_fieldcat-seltext_l = 'Sales Order'.
  lwa_fieldcat-hotspot = 'X'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 2.
  lwa_fieldcat-fieldname = 'ERDAT'.
  lwa_fieldcat-seltext_l = 'Created On'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 3.
  lwa_fieldcat-fieldname = 'ERNAM'.
  lwa_fieldcat-seltext_l = 'Created By'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 4.
  lwa_fieldcat-fieldname = 'KUNNR'.
  lwa_fieldcat-seltext_l = 'Customer'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 5.
  lwa_fieldcat-fieldname = 'NAME1'.
  lwa_fieldcat-seltext_l = 'Customer Name'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 6.
  lwa_fieldcat-fieldname = 'VKORG'.
  lwa_fieldcat-seltext_l = 'Sales Org.'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 7.
  lwa_fieldcat-fieldname = 'POSNR'.
  lwa_fieldcat-seltext_l = 'Item'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 8.
  lwa_fieldcat-fieldname = 'MATNR'.
  lwa_fieldcat-seltext_l = 'Material'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 9.
  lwa_fieldcat-fieldname = 'MAKTX'.
  lwa_fieldcat-seltext_l = 'Material Description'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 10.
  lwa_fieldcat-fieldname = 'KWMENG'.
  lwa_fieldcat-seltext_l = 'Order Quantity'.
  lwa_fieldcat-do_sum = 'X'.
  lwa_fieldcat-qfieldname = 'VRKME'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 11.
  lwa_fieldcat-fieldname = 'VRKME'.
  lwa_fieldcat-seltext_l = 'Sales Unit'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 12.
  lwa_fieldcat-fieldname = 'NETPR'.
  lwa_fieldcat-seltext_l = 'Net Price'.
  lwa_fieldcat-cfieldname = 'WAERK'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 13.
  lwa_fieldcat-fieldname = 'NETWR'.
  lwa_fieldcat-seltext_l = 'Net Value'.
  lwa_fieldcat-do_sum = 'X'.
  lwa_fieldcat-cfieldname = 'WAERK'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-col_pos = 14.
  lwa_fieldcat-fieldname = 'WAERK'.
  lwa_fieldcat-seltext_l = 'Currency'.
  APPEND lwa_fieldcat TO lt_fieldcat.

ENDFORM.

*---------------------------------------------------------------------*
* 10. SORTING AND SUBTOTAL CONFIGURATION
*---------------------------------------------------------------------*

FORM build_sort.

  CLEAR lt_sort.

  "First sort by Sales Order
  CLEAR lwa_sort.
  lwa_sort-spos      = 1.
  lwa_sort-fieldname = 'VBELN'.
  lwa_sort-up        = 'X'.
  lwa_sort-subtot    = 'X'.
  APPEND lwa_sort TO lt_sort.

  "Second sort by Currency
  CLEAR lwa_sort.
  lwa_sort-spos      = 2.
  lwa_sort-fieldname = 'WAERK'.
  lwa_sort-up        = 'X'.
  APPEND lwa_sort TO lt_sort.

ENDFORM.

*---------------------------------------------------------------------*
* 11. CLASSICAL LIST ALV
*---------------------------------------------------------------------*
FORM build_list_events.

  CLEAR: lt_events, lwa_event.

  CALL FUNCTION 'REUSE_ALV_EVENTS_GET'
    EXPORTING
      i_list_type = 0
    IMPORTING
      et_events   = lt_events.

  READ TABLE lt_events INTO lwa_event
    WITH KEY name = slis_ev_top_of_page.

  IF sy-subrc = 0.
    lwa_event-form = 'TOP_PAGE'.
    MODIFY lt_events FROM lwa_event INDEX sy-tabix.
  ENDIF.

ENDFORM.


FORM display_list_alv.

  CLEAR lwa_variant.
  lwa_variant-report = sy-repid.

  lwa_layout-zebra = 'X'.
  lwa_layout-colwidth_optimize = 'X'.

  PERFORM build_list_events.

  CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
    EXPORTING
      i_callback_program      = sy-repid
      i_callback_user_command = 'USER_COMMAND'
      is_layout               = lwa_layout
      it_fieldcat             = lt_fieldcat
      it_sort                 = lt_sort
      is_variant              = lwa_variant
      i_save                  = 'A'
      it_events               = lt_events
    TABLES
      t_outtab                = lt_final
    EXCEPTIONS
      program_error           = 1
      OTHERS                  = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error while displaying List ALV' TYPE 'I'.
  ENDIF.

ENDFORM.

*---------------------------------------------------------------------*
* 12. ALV GRID DISPLAY
*---------------------------------------------------------------------*
FORM display_grid_alv.

  CLEAR lwa_variant.
  lwa_variant-report = sy-repid.

  lwa_layout-zebra = 'X'.
  lwa_layout-colwidth_optimize = 'X'.

  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
    EXPORTING
      i_callback_program       = sy-repid
      i_callback_top_of_page   = 'TOP_PAGE'
      i_callback_user_command  = 'USER_COMMAND'
      is_layout                = lwa_layout
      it_fieldcat              = lt_fieldcat
      it_sort                  = lt_sort
      is_variant               = lwa_variant
      i_save                   = 'A'
    TABLES
      t_outtab                 = lt_final
    EXCEPTIONS
      program_error            = 1
      OTHERS                   = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error while displaying Grid ALV' TYPE 'I'.
  ENDIF.

ENDFORM.

*---------------------------------------------------------------------*
* 13. FIELD CATALOG FOR HIERARCHICAL ALV
*---------------------------------------------------------------------*
FORM build_hier_fieldcat.

  CLEAR lt_fieldcat.

* Header fields - VBAK and customer details

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAK'.
  lwa_fieldcat-fieldname = 'VBELN'.
  lwa_fieldcat-seltext_l = 'Sales Order'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAK'.
  lwa_fieldcat-fieldname = 'ERDAT'.
  lwa_fieldcat-seltext_l = 'Created On'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAK'.
  lwa_fieldcat-fieldname = 'ERNAM'.
  lwa_fieldcat-seltext_l = 'Created By'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAK'.
  lwa_fieldcat-fieldname = 'KUNNR'.
  lwa_fieldcat-seltext_l = 'Customer'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAK'.
  lwa_fieldcat-fieldname = 'NAME1'.
  lwa_fieldcat-seltext_l = 'Customer Name'.
  APPEND lwa_fieldcat TO lt_fieldcat.

* Item fields - VBAP and material details

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'POSNR'.
  lwa_fieldcat-seltext_l = 'Item'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'MATNR'.
  lwa_fieldcat-seltext_l = 'Material'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'MAKTX'.
  lwa_fieldcat-seltext_l = 'Material Description'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'KWMENG'.
  lwa_fieldcat-seltext_l = 'Order Quantity'.
  lwa_fieldcat-qfieldname = 'VRKME'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'VRKME'.
  lwa_fieldcat-seltext_l = 'Sales Unit'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'NETPR'.
  lwa_fieldcat-seltext_l = 'Net Price'.
  lwa_fieldcat-cfieldname = 'WAERK'.
  APPEND lwa_fieldcat TO lt_fieldcat.

  CLEAR lwa_fieldcat.
  lwa_fieldcat-tabname = 'LT_VBAP'.
  lwa_fieldcat-fieldname = 'NETWR'.
  lwa_fieldcat-seltext_l = 'Net Value'.
  lwa_fieldcat-cfieldname = 'WAERK'.
  APPEND lwa_fieldcat TO lt_fieldcat.

ENDFORM.

*---------------------------------------------------------------------*
* 14. HIERARCHICAL SEQUENTIAL ALV
*---------------------------------------------------------------------*
FORM display_hier_alv.

  CLEAR ls_keyinfo.
  ls_keyinfo-header01 = 'VBELN'.
  ls_keyinfo-item01   = 'VBELN'.

  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
    EXPORTING
      i_callback_program = sy-repid
      it_fieldcat        = lt_fieldcat
      i_tabname_header   = 'LT_VBAK'
      i_tabname_item     = 'LT_VBAP'
      is_keyinfo         = ls_keyinfo
    TABLES
      t_outtab_header    = lt_vbak
      t_outtab_item      = lt_vbap
    EXCEPTIONS
      program_error      = 1
      OTHERS             = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error while displaying Hierarchical ALV' TYPE 'I'.
  ENDIF.

ENDFORM.

*---------------------------------------------------------------------*
* 15. FIELD CATALOGS FOR BLOCK ALV
*---------------------------------------------------------------------*
FORM build_block_fieldcats.

  CLEAR: lt_fieldcat_vbak, lt_fieldcat_vbap.

* Header block

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 1.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'VBELN'.
  lwa_fieldcat_vbak-seltext_l = 'Sales Order'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 2.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'ERDAT'.
  lwa_fieldcat_vbak-seltext_l = 'Created On'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 3.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'ERNAM'.
  lwa_fieldcat_vbak-seltext_l = 'Created By'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 4.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'KUNNR'.
  lwa_fieldcat_vbak-seltext_l = 'Customer'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 5.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'NAME1'.
  lwa_fieldcat_vbak-seltext_l = 'Customer Name'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 6.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'VKORG'.
  lwa_fieldcat_vbak-seltext_l = 'Sales Org.'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

  CLEAR lwa_fieldcat_vbak.
  lwa_fieldcat_vbak-col_pos = 7.
  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
  lwa_fieldcat_vbak-fieldname = 'WAERK'.
  lwa_fieldcat_vbak-seltext_l = 'Currency'.
  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.

* Item block

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 1.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'VBELN'.
  lwa_fieldcat_vbap-seltext_l = 'Sales Order'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 2.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'POSNR'.
  lwa_fieldcat_vbap-seltext_l = 'Item'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 3.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'MATNR'.
  lwa_fieldcat_vbap-seltext_l = 'Material'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 4.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'MAKTX'.
  lwa_fieldcat_vbap-seltext_l = 'Material Description'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 5.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'KWMENG'.
  lwa_fieldcat_vbap-seltext_l = 'Order Quantity'.
  lwa_fieldcat_vbap-qfieldname = 'VRKME'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 6.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'VRKME'.
  lwa_fieldcat_vbap-seltext_l = 'Sales Unit'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 7.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'NETPR'.
  lwa_fieldcat_vbap-seltext_l = 'Net Price'.
  lwa_fieldcat_vbap-cfieldname = 'WAERK'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 8.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'NETWR'.
  lwa_fieldcat_vbap-seltext_l = 'Net Value'.
  lwa_fieldcat_vbap-cfieldname = 'WAERK'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

  CLEAR lwa_fieldcat_vbap.
  lwa_fieldcat_vbap-col_pos = 9.
  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
  lwa_fieldcat_vbap-fieldname = 'WAERK'.
  lwa_fieldcat_vbap-seltext_l = 'Currency'.
  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.

ENDFORM.

*---------------------------------------------------------------------*
* 16. BLOCK ALV
*---------------------------------------------------------------------*
FORM display_block_alv.

  lwa_layout_vbak-zebra = 'X'.
  lwa_layout_vbak-colwidth_optimize = 'X'.

  lwa_layout_vbap-zebra = 'X'.
  lwa_layout_vbap-colwidth_optimize = ' '.

  LOOP AT lt_fieldcat_vbap INTO lwa_fieldcat.

  CASE lwa_fieldcat-fieldname.

    WHEN 'VBELN'.
      lwa_fieldcat-outputlen = 10.

    WHEN 'POSNR'.
      lwa_fieldcat-outputlen = 6.

    WHEN 'MATNR'.
      lwa_fieldcat-outputlen = 18.

    WHEN 'MAKTX'.
      lwa_fieldcat-outputlen = 30.

    WHEN 'KWMENG'.
      lwa_fieldcat-outputlen = 12.

    WHEN 'VRKME'.
      lwa_fieldcat-outputlen = 5.

    WHEN 'NETPR'.
      lwa_fieldcat-outputlen = 12.

    WHEN 'NETWR'.
      lwa_fieldcat-outputlen = 15.

    WHEN 'WAERK'.
      lwa_fieldcat-outputlen = 5.

  ENDCASE.

  MODIFY lt_fieldcat_vbap FROM lwa_fieldcat.

ENDLOOP.

  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_INIT'
    EXPORTING
      i_callback_program = sy-repid.

  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_APPEND'
    EXPORTING
      is_layout   = lwa_layout_vbak
      it_fieldcat = lt_fieldcat_vbak
      i_tabname   = 'LT_VBAK'
      it_events = lt_events
    TABLES
      t_outtab    = lt_vbak.

  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_APPEND'
    EXPORTING
      is_layout   = lwa_layout_vbap
      it_fieldcat = lt_fieldcat_vbap
      i_tabname   = 'LT_VBAP'
      it_events = lt_events
    TABLES
      t_outtab    = lt_vbap.

  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_DISPLAY'
    EXCEPTIONS
      program_error = 1
      OTHERS        = 2.

  IF sy-subrc <> 0.
    MESSAGE 'Error while displaying Block ALV' TYPE 'I'.
  ENDIF.

ENDFORM.

*---------------------------------------------------------------------*
* 17. TOP-OF-PAGE CALLBACK
*---------------------------------------------------------------------*
FORM top_page.

  REFRESH lt_list.
  CLEAR lwa_list.

  lwa_list-typ = 'H'.
  lwa_list-info = 'SALES ORDER MANAGEMENT AND REPORTING'.
  APPEND lwa_list TO lt_list.

  CLEAR lwa_list.
  DESCRIBE TABLE lt_vbak LINES lv_lines.
  lwa_list-typ = 'S'.
  lwa_list-key = 'Sales Orders'.
  lwa_list-info = lv_lines.
  APPEND lwa_list TO lt_list.

  CLEAR lwa_list.
  DESCRIBE TABLE lt_final LINES lv_lines.
  lwa_list-typ = 'S'.
  lwa_list-key = 'Sales Order Items'.
  lwa_list-info = lv_lines.
  APPEND lwa_list TO lt_list.

  LOOP AT lt_currency_total INTO lwa_currency_total.
    CLEAR: lwa_list, lv_amount, lv_info.

    WRITE lwa_currency_total-netwr TO lv_amount
      CURRENCY lwa_currency_total-waerk.

    CONCATENATE lv_amount lwa_currency_total-waerk
      INTO lv_info SEPARATED BY space.

    lwa_list-typ = 'S'.
    lwa_list-key = 'Total Net Value'.
    lwa_list-info = lv_info.
    APPEND lwa_list TO lt_list.
  ENDLOOP.

  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
    EXPORTING
      it_list_commentary = lt_list.

ENDFORM.

*---------------------------------------------------------------------*
* 18. USER COMMAND - DOUBLE CLICK TO VA03
*---------------------------------------------------------------------*
FORM user_command USING r_ucomm LIKE sy-ucomm
                        rs_selfield TYPE slis_selfield.

  IF r_ucomm = '&IC1'
     AND rs_selfield-fieldname = 'VBELN'
     AND rs_selfield-value IS NOT INITIAL.

    SET PARAMETER ID 'AUN' FIELD rs_selfield-value.
    CALL TRANSACTION 'VA03' AND SKIP FIRST SCREEN.

  ENDIF.

ENDFORM.

*---------------------------------------------------------------------*
* END OF REPORT
*---------------------------------------------------------------------*




*
*TYPE-POOLS: slis.
*
**---------------------------------------------------------------------*
** 1. TYPES
**---------------------------------------------------------------------*
*TYPES: BEGIN OF lty_vbak,
*         vbeln TYPE vbeln_va,
*         erdat TYPE erdat,
*         erzet TYPE erzet,
*         ernam TYPE ernam,
*         vbtyp TYPE vbtyp,
*         kunnr TYPE kunnr,
*         name1 TYPE kna1-name1,
*         vkorg TYPE vkorg,
*         vtweg TYPE vtweg,
*         spart TYPE spart,
*         waerk TYPE waerk,
*       END OF lty_vbak.
*
*TYPES: BEGIN OF lty_vbap,
*         vbeln  TYPE vbeln_va,
*         posnr  TYPE posnr_va,
*         matnr  TYPE matnr,
*         maktx  TYPE maktx,
*         kwmeng TYPE kwmeng,
*         vrkme  TYPE vrkme,
*         netpr  TYPE netpr,
*         netwr  TYPE netwr,
*         waerk  TYPE waerk,
*       END OF lty_vbap.
*
*TYPES: BEGIN OF lty_kna1,
*         kunnr TYPE kunnr,
*         name1 TYPE kna1-name1,
*       END OF lty_kna1.
*
*TYPES: BEGIN OF lty_makt,
*         matnr TYPE matnr,
*         spras TYPE spras,
*         maktx TYPE maktx,
*       END OF lty_makt.
*
*TYPES: BEGIN OF lty_final,
*         vbeln  TYPE vbeln_va,
*         erdat  TYPE erdat,
*         erzet  TYPE erzet,
*         ernam  TYPE ernam,
*         vbtyp  TYPE vbtyp,
*         kunnr  TYPE kunnr,
*         name1  TYPE name1_gp,
*         vkorg  TYPE vkorg,
*         vtweg  TYPE vtweg,
*         spart  TYPE spart,
*         posnr  TYPE posnr_va,
*         matnr  TYPE matnr,
*         maktx  TYPE maktx,
*         kwmeng TYPE kwmeng,
*         vrkme  TYPE vrkme,
*         netpr  TYPE netpr,
*         netwr  TYPE netwr,
*         waerk  TYPE waerk,
*       END OF lty_final.
*
*TYPES: BEGIN OF lty_currency_total,
*         waerk TYPE waerk,
*         netwr TYPE netwr,
*       END OF lty_currency_total.
*
**---------------------------------------------------------------------*
** 2. DATA DECLARATIONS
**---------------------------------------------------------------------*
*DATA: lt_vbak TYPE STANDARD TABLE OF lty_vbak,
*      lwa_vbak TYPE lty_vbak,
*      lt_vbap TYPE STANDARD TABLE OF lty_vbap,
*      lwa_vbap TYPE lty_vbap,
*      lt_kna1 TYPE STANDARD TABLE OF lty_kna1,
*      lwa_kna1 TYPE lty_kna1,
*      lt_makt TYPE STANDARD TABLE OF lty_makt,
*      lwa_makt TYPE lty_makt,
*      lt_final TYPE STANDARD TABLE OF lty_final,
*      lwa_final TYPE lty_final.
*
*DATA: lt_fieldcat TYPE slis_t_fieldcat_alv,
*      lwa_fieldcat TYPE slis_fieldcat_alv,
*      lt_fieldcat_vbak TYPE slis_t_fieldcat_alv,
*      lwa_fieldcat_vbak TYPE slis_fieldcat_alv,
*      lt_fieldcat_vbap TYPE slis_t_fieldcat_alv,
*      lwa_fieldcat_vbap TYPE slis_fieldcat_alv.
*
*DATA: lwa_layout TYPE slis_layout_alv,
*      lwa_layout_vbak TYPE slis_layout_alv,
*      lwa_layout_vbap TYPE slis_layout_alv,
*      lwa_variant TYPE disvariant,
*      lt_sort TYPE slis_t_sortinfo_alv,
*      lwa_sort TYPE slis_sortinfo_alv,
*      ls_keyinfo TYPE slis_keyinfo_alv.
*
*DATA: lt_events TYPE slis_t_event,
*      lwa_event TYPE slis_alv_event.
*
*DATA: lt_list TYPE slis_t_listheader,
*      lwa_list TYPE slis_listheader,
*      lv_lines TYPE char10,
*      lv_amount TYPE char30,
*      lv_info TYPE char60.
*
*DATA: lt_currency_total TYPE STANDARD TABLE OF lty_currency_total,
*      lwa_currency_total TYPE lty_currency_total.
*
**---------------------------------------------------------------------*
** 3. SELECTION SCREEN
**---------------------------------------------------------------------*
*SELECTION-SCREEN BEGIN OF BLOCK b1 WITH FRAME TITLE text-001.
*  SELECT-OPTIONS:
*    s_vbeln FOR lwa_vbak-vbeln,
*    s_erdat FOR lwa_vbak-erdat,
*    s_ernam FOR lwa_vbak-ernam,
*    s_kunnr FOR lwa_vbak-kunnr,
*    s_matnr FOR lwa_vbap-matnr.
*SELECTION-SCREEN END OF BLOCK b1.
*
*SELECTION-SCREEN BEGIN OF BLOCK b2 WITH FRAME TITLE text-002.
*  PARAMETERS:
*    p_list  RADIOBUTTON GROUP g1 DEFAULT 'X',
*    p_grid  RADIOBUTTON GROUP g1,
*    p_hier  RADIOBUTTON GROUP g1,
*    p_block RADIOBUTTON GROUP g1.
*SELECTION-SCREEN END OF BLOCK b2.
*
**---------------------------------------------------------------------*
** 4. MAIN PROCESS
**---------------------------------------------------------------------*
*START-OF-SELECTION.
*
*  PERFORM get_data.
*
*  IF lt_vbak IS INITIAL.
*    MESSAGE 'No sales orders found for the selected criteria' TYPE 'I'.
*    RETURN.
*  ENDIF.
*
*  PERFORM enrich_data.
*  PERFORM prepare_final_data.
*
*  IF lt_final IS INITIAL.
*    MESSAGE 'No sales order items found for the selected criteria' TYPE 'I'.
*    RETURN.
*  ENDIF.
*
*  PERFORM calculate_currency_totals.
*
*  IF p_list = 'X'.
*    PERFORM build_final_fieldcat.
*    PERFORM build_sort.
*    PERFORM display_list_alv.
*
*  ELSEIF p_grid = 'X'.
*    PERFORM build_final_fieldcat.
*    PERFORM build_sort.
*    PERFORM display_grid_alv.
*
*  ELSEIF p_hier = 'X'.
*    PERFORM build_hier_fieldcat.
*    PERFORM display_hier_alv.
*
*  ELSEIF p_block = 'X'.
*    PERFORM build_block_fieldcats.
*    PERFORM display_block_alv.
*  ENDIF.
*
**---------------------------------------------------------------------*
** 5. FETCH SALES ORDER HEADER AND ITEM DATA
**---------------------------------------------------------------------*
*FORM get_data.
*
*  CLEAR: lt_vbak, lt_vbap, lt_kna1, lt_makt, lt_final.
*
*  SELECT vbeln erdat erzet ernam vbtyp kunnr
*         vkorg vtweg spart waerk
*    FROM vbak
*    INTO CORRESPONDING FIELDS OF TABLE lt_vbak
*    WHERE vbeln IN s_vbeln
*      AND erdat IN s_erdat
*      AND ernam IN s_ernam
*      AND kunnr IN s_kunnr.
*
*  IF lt_vbak IS INITIAL.
*    RETURN.
*  ENDIF.
*
*  SORT lt_vbak BY vbeln.
*
*  SELECT vbeln posnr matnr kwmeng vrkme netpr netwr
*    FROM vbap
*    INTO CORRESPONDING FIELDS OF TABLE lt_vbap
*    FOR ALL ENTRIES IN lt_vbak
*    WHERE vbeln = lt_vbak-vbeln
*      AND matnr IN s_matnr.
*
*  SORT lt_vbap BY vbeln posnr.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 6. ENRICH DATA WITH CUSTOMER AND MATERIAL DESCRIPTIONS
**---------------------------------------------------------------------*
*FORM enrich_data.
*
*  DATA: lv_tabix TYPE sy-tabix.
*
*  IF lt_vbak IS NOT INITIAL.
*    SELECT kunnr name1
*      FROM kna1
*      INTO TABLE lt_kna1
*      FOR ALL ENTRIES IN lt_vbak
*      WHERE kunnr = lt_vbak-kunnr.
*  ENDIF.
*
*  IF lt_vbap IS NOT INITIAL.
*    SELECT matnr spras maktx
*      FROM makt
*      INTO TABLE lt_makt
*      FOR ALL ENTRIES IN lt_vbap
*      WHERE matnr = lt_vbap-matnr
*        AND spras = sy-langu.
*  ENDIF.
*
*  SORT lt_kna1 BY kunnr.
*  SORT lt_makt BY matnr spras.
*
*  LOOP AT lt_vbak INTO lwa_vbak.
*    lv_tabix = sy-tabix.
*
*    READ TABLE lt_kna1 INTO lwa_kna1
*      WITH KEY kunnr = lwa_vbak-kunnr
*      BINARY SEARCH.
*
*    IF sy-subrc = 0.
*      lwa_vbak-name1 = lwa_kna1-name1.
*      MODIFY lt_vbak FROM lwa_vbak INDEX lv_tabix.
*    ENDIF.
*  ENDLOOP.
*
*  LOOP AT lt_vbap INTO lwa_vbap.
*    lv_tabix = sy-tabix.
*
*    READ TABLE lt_makt INTO lwa_makt
*      WITH KEY matnr = lwa_vbap-matnr
*               spras = sy-langu
*      BINARY SEARCH.
*
*    IF sy-subrc = 0.
*      lwa_vbap-maktx = lwa_makt-maktx.
*    ENDIF.
*
*    READ TABLE lt_vbak INTO lwa_vbak
*      WITH KEY vbeln = lwa_vbap-vbeln
*      BINARY SEARCH.
*
*    IF sy-subrc = 0.
*      lwa_vbap-waerk = lwa_vbak-waerk.
*    ENDIF.
*
*    MODIFY lt_vbap FROM lwa_vbap INDEX lv_tabix.
*  ENDLOOP.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 7. PREPARE FLAT DATA FOR LIST AND GRID ALV
**---------------------------------------------------------------------*
*FORM prepare_final_data.
*
*  DATA: lv_tabix TYPE sy-tabix.
*
*  CLEAR lt_final.
*
*  LOOP AT lt_vbak INTO lwa_vbak.
*
*    LOOP AT lt_vbap INTO lwa_vbap
*      WHERE vbeln = lwa_vbak-vbeln.
*
*      CLEAR lwa_final.
*
*      MOVE-CORRESPONDING lwa_vbak TO lwa_final.
*      MOVE-CORRESPONDING lwa_vbap TO lwa_final.
*
*      APPEND lwa_final TO lt_final.
*
*    ENDLOOP.
*
*  ENDLOOP.
*
*  SORT lt_final BY waerk vbeln posnr.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 8. CALCULATE NET VALUE TOTALS PER CURRENCY
**---------------------------------------------------------------------*
*FORM calculate_currency_totals.
*
*  CLEAR lt_currency_total.
*
*  LOOP AT lt_final INTO lwa_final.
*    CLEAR lwa_currency_total.
*    lwa_currency_total-waerk = lwa_final-waerk.
*    lwa_currency_total-netwr = lwa_final-netwr.
*    COLLECT lwa_currency_total INTO lt_currency_total.
*  ENDLOOP.
*
*  SORT lt_currency_total BY waerk.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 9. FIELD CATALOG FOR LIST AND GRID ALV
**---------------------------------------------------------------------*
*FORM build_final_fieldcat.
*
*  CLEAR lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 1.
*  lwa_fieldcat-fieldname = 'VBELN'.
*  lwa_fieldcat-seltext_l = 'Sales Order'.
*  lwa_fieldcat-hotspot = 'X'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 2.
*  lwa_fieldcat-fieldname = 'ERDAT'.
*  lwa_fieldcat-seltext_l = 'Created On'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 3.
*  lwa_fieldcat-fieldname = 'ERNAM'.
*  lwa_fieldcat-seltext_l = 'Created By'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 4.
*  lwa_fieldcat-fieldname = 'KUNNR'.
*  lwa_fieldcat-seltext_l = 'Customer'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 5.
*  lwa_fieldcat-fieldname = 'NAME1'.
*  lwa_fieldcat-seltext_l = 'Customer Name'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 6.
*  lwa_fieldcat-fieldname = 'VKORG'.
*  lwa_fieldcat-seltext_l = 'Sales Org.'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 7.
*  lwa_fieldcat-fieldname = 'POSNR'.
*  lwa_fieldcat-seltext_l = 'Item'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 8.
*  lwa_fieldcat-fieldname = 'MATNR'.
*  lwa_fieldcat-seltext_l = 'Material'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 9.
*  lwa_fieldcat-fieldname = 'MAKTX'.
*  lwa_fieldcat-seltext_l = 'Material Description'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 10.
*  lwa_fieldcat-fieldname = 'KWMENG'.
*  lwa_fieldcat-seltext_l = 'Order Quantity'.
*  lwa_fieldcat-do_sum = 'X'.
*  lwa_fieldcat-qfieldname = 'VRKME'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 11.
*  lwa_fieldcat-fieldname = 'VRKME'.
*  lwa_fieldcat-seltext_l = 'Sales Unit'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 12.
*  lwa_fieldcat-fieldname = 'NETPR'.
*  lwa_fieldcat-seltext_l = 'Net Price'.
*  lwa_fieldcat-cfieldname = 'WAERK'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 13.
*  lwa_fieldcat-fieldname = 'NETWR'.
*  lwa_fieldcat-seltext_l = 'Net Value'.
*  lwa_fieldcat-do_sum = 'X'.
*  lwa_fieldcat-cfieldname = 'WAERK'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-col_pos = 14.
*  lwa_fieldcat-fieldname = 'WAERK'.
*  lwa_fieldcat-seltext_l = 'Currency'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 10. SORTING AND SUBTOTAL CONFIGURATION
**---------------------------------------------------------------------*
*FORM build_sort.
*
*  CLEAR lt_sort.
*
*  CLEAR lwa_sort.
*  lwa_sort-fieldname = 'WAERK'.
*  lwa_sort-up = 'X'.
*  APPEND lwa_sort TO lt_sort.
*
*  CLEAR lwa_sort.
*  lwa_sort-fieldname = 'VBELN'.
*  lwa_sort-up = 'X'.
*  lwa_sort-subtot = 'X'.
*  APPEND lwa_sort TO lt_sort.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 11. CLASSICAL LIST ALV
**---------------------------------------------------------------------*
*FORM display_list_alv.
*
*  CLEAR lwa_variant.
*  lwa_variant-report = sy-repid.
*
*  lwa_layout-zebra = 'X'.
*  lwa_layout-colwidth_optimize = 'X'.
*
*  CALL FUNCTION 'REUSE_ALV_LIST_DISPLAY'
*    EXPORTING
*      i_callback_program       = sy-repid
*      i_callback_top_of_page   = 'TOP_PAGE'
*      i_callback_user_command  = 'USER_COMMAND'
*      is_layout                = lwa_layout
*      it_fieldcat              = lt_fieldcat
*      it_sort                  = lt_sort
*      is_variant               = lwa_variant
*      i_save                   = 'A'
*    TABLES
*      t_outtab                 = lt_final
*    EXCEPTIONS
*      program_error            = 1
*      OTHERS                   = 2.
*
*  IF sy-subrc <> 0.
*    MESSAGE 'Error while displaying List ALV' TYPE 'I'.
*  ENDIF.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 12. ALV GRID DISPLAY
**---------------------------------------------------------------------*
*FORM display_grid_alv.
*
*  CLEAR lwa_variant.
*  lwa_variant-report = sy-repid.
*
*  lwa_layout-zebra = 'X'.
*  lwa_layout-colwidth_optimize = 'X'.
*
*  CALL FUNCTION 'REUSE_ALV_GRID_DISPLAY'
*    EXPORTING
*      i_callback_program       = sy-repid
*      i_callback_top_of_page   = 'TOP_PAGE'
*      i_callback_user_command  = 'USER_COMMAND'
*      is_layout                = lwa_layout
*      it_fieldcat              = lt_fieldcat
*      it_sort                  = lt_sort
*      is_variant               = lwa_variant
*      i_save                   = 'A'
*    TABLES
*      t_outtab                 = lt_final
*    EXCEPTIONS
*      program_error            = 1
*      OTHERS                   = 2.
*
*  IF sy-subrc <> 0.
*    MESSAGE 'Error while displaying Grid ALV' TYPE 'I'.
*  ENDIF.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 13. FIELD CATALOG FOR HIERARCHICAL ALV
**---------------------------------------------------------------------*
*FORM build_hier_fieldcat.
*
*  CLEAR lt_fieldcat.
*
** Header fields - VBAK and customer details
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAK'.
*  lwa_fieldcat-fieldname = 'VBELN'.
*  lwa_fieldcat-seltext_l = 'Sales Order'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAK'.
*  lwa_fieldcat-fieldname = 'ERDAT'.
*  lwa_fieldcat-seltext_l = 'Created On'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAK'.
*  lwa_fieldcat-fieldname = 'ERNAM'.
*  lwa_fieldcat-seltext_l = 'Created By'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAK'.
*  lwa_fieldcat-fieldname = 'KUNNR'.
*  lwa_fieldcat-seltext_l = 'Customer'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAK'.
*  lwa_fieldcat-fieldname = 'NAME1'.
*  lwa_fieldcat-seltext_l = 'Customer Name'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
** Item fields - VBAP and material details
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'POSNR'.
*  lwa_fieldcat-seltext_l = 'Item'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'MATNR'.
*  lwa_fieldcat-seltext_l = 'Material'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'MAKTX'.
*  lwa_fieldcat-seltext_l = 'Material Description'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'KWMENG'.
*  lwa_fieldcat-seltext_l = 'Order Quantity'.
*  lwa_fieldcat-qfieldname = 'VRKME'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'VRKME'.
*  lwa_fieldcat-seltext_l = 'Sales Unit'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'NETPR'.
*  lwa_fieldcat-seltext_l = 'Net Price'.
*  lwa_fieldcat-cfieldname = 'WAERK'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*  CLEAR lwa_fieldcat.
*  lwa_fieldcat-tabname = 'LT_VBAP'.
*  lwa_fieldcat-fieldname = 'NETWR'.
*  lwa_fieldcat-seltext_l = 'Net Value'.
*  lwa_fieldcat-cfieldname = 'WAERK'.
*  APPEND lwa_fieldcat TO lt_fieldcat.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 14. HIERARCHICAL SEQUENTIAL ALV
**---------------------------------------------------------------------*
*FORM display_hier_alv.
*
*  CLEAR ls_keyinfo.
*  ls_keyinfo-header01 = 'VBELN'.
*  ls_keyinfo-item01   = 'VBELN'.
*
*  CALL FUNCTION 'REUSE_ALV_HIERSEQ_LIST_DISPLAY'
*    EXPORTING
*      i_callback_program = sy-repid
*      it_fieldcat        = lt_fieldcat
*      i_tabname_header   = 'LT_VBAK'
*      i_tabname_item     = 'LT_VBAP'
*      is_keyinfo         = ls_keyinfo
*    TABLES
*      t_outtab_header    = lt_vbak
*      t_outtab_item      = lt_vbap
*    EXCEPTIONS
*      program_error      = 1
*      OTHERS             = 2.
*
*  IF sy-subrc <> 0.
*    MESSAGE 'Error while displaying Hierarchical ALV' TYPE 'I'.
*  ENDIF.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 15. FIELD CATALOGS FOR BLOCK ALV
**---------------------------------------------------------------------*
*FORM build_block_fieldcats.
*
*  CLEAR: lt_fieldcat_vbak, lt_fieldcat_vbap.
*
** Header block
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 1.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'VBELN'.
*  lwa_fieldcat_vbak-seltext_l = 'Sales Order'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 2.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'ERDAT'.
*  lwa_fieldcat_vbak-seltext_l = 'Created On'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 3.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'ERNAM'.
*  lwa_fieldcat_vbak-seltext_l = 'Created By'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 4.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'KUNNR'.
*  lwa_fieldcat_vbak-seltext_l = 'Customer'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 5.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'NAME1'.
*  lwa_fieldcat_vbak-seltext_l = 'Customer Name'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 6.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'VKORG'.
*  lwa_fieldcat_vbak-seltext_l = 'Sales Org.'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
*  CLEAR lwa_fieldcat_vbak.
*  lwa_fieldcat_vbak-col_pos = 7.
*  lwa_fieldcat_vbak-tabname = 'LT_VBAK'.
*  lwa_fieldcat_vbak-fieldname = 'WAERK'.
*  lwa_fieldcat_vbak-seltext_l = 'Currency'.
*  APPEND lwa_fieldcat_vbak TO lt_fieldcat_vbak.
*
** Item block
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 1.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'VBELN'.
*  lwa_fieldcat_vbap-seltext_l = 'Sales Order'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 2.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'POSNR'.
*  lwa_fieldcat_vbap-seltext_l = 'Item'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 3.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'MATNR'.
*  lwa_fieldcat_vbap-seltext_l = 'Material'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 4.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'MAKTX'.
*  lwa_fieldcat_vbap-seltext_l = 'Material Description'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 5.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'KWMENG'.
*  lwa_fieldcat_vbap-seltext_l = 'Order Quantity'.
*  lwa_fieldcat_vbap-qfieldname = 'VRKME'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 6.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'VRKME'.
*  lwa_fieldcat_vbap-seltext_l = 'Sales Unit'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 7.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'NETPR'.
*  lwa_fieldcat_vbap-seltext_l = 'Net Price'.
*  lwa_fieldcat_vbap-cfieldname = 'WAERK'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 8.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'NETWR'.
*  lwa_fieldcat_vbap-seltext_l = 'Net Value'.
*  lwa_fieldcat_vbap-cfieldname = 'WAERK'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*  CLEAR lwa_fieldcat_vbap.
*  lwa_fieldcat_vbap-col_pos = 9.
*  lwa_fieldcat_vbap-tabname = 'LT_VBAP'.
*  lwa_fieldcat_vbap-fieldname = 'WAERK'.
*  lwa_fieldcat_vbap-seltext_l = 'Currency'.
*  APPEND lwa_fieldcat_vbap TO lt_fieldcat_vbap.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 16. BLOCK ALV
**---------------------------------------------------------------------*
*FORM display_block_alv.
*
*  lwa_layout_vbak-zebra = 'X'.
*  lwa_layout_vbak-colwidth_optimize = 'X'.
*
*  lwa_layout_vbap-zebra = 'X'.
*  lwa_layout_vbap-colwidth_optimize = 'X'.
*
*  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_INIT'
*    EXPORTING
*      i_callback_program = sy-repid.
*
*  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_APPEND'
*    EXPORTING
*      is_layout   = lwa_layout_vbak
*      it_fieldcat = lt_fieldcat_vbak
*      i_tabname   = 'LT_VBAK'
*    TABLES
*      t_outtab    = lt_vbak.
*
*  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_APPEND'
*    EXPORTING
*      is_layout   = lwa_layout_vbap
*      it_fieldcat = lt_fieldcat_vbap
*      i_tabname   = 'LT_VBAP'
*    TABLES
*      t_outtab    = lt_vbap.
*
*  CALL FUNCTION 'REUSE_ALV_BLOCK_LIST_DISPLAY'
*    EXCEPTIONS
*      program_error = 1
*      OTHERS        = 2.
*
*  IF sy-subrc <> 0.
*    MESSAGE 'Error while displaying Block ALV' TYPE 'I'.
*  ENDIF.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 17. TOP-OF-PAGE CALLBACK
**---------------------------------------------------------------------*
*FORM top_page.
*
*  REFRESH lt_list.
*  CLEAR lwa_list.
*
*  lwa_list-typ = 'H'.
*  lwa_list-info = 'SALES ORDER MANAGEMENT AND REPORTING'.
*  APPEND lwa_list TO lt_list.
*
*  CLEAR lwa_list.
*  DESCRIBE TABLE lt_vbak LINES lv_lines.
*  lwa_list-typ = 'S'.
*  lwa_list-key = 'Sales Orders'.
*  lwa_list-info = lv_lines.
*  APPEND lwa_list TO lt_list.
*
*  CLEAR lwa_list.
*  DESCRIBE TABLE lt_final LINES lv_lines.
*  lwa_list-typ = 'S'.
*  lwa_list-key = 'Sales Order Items'.
*  lwa_list-info = lv_lines.
*  APPEND lwa_list TO lt_list.
*
*  LOOP AT lt_currency_total INTO lwa_currency_total.
*    CLEAR: lwa_list, lv_amount, lv_info.
*
*    WRITE lwa_currency_total-netwr TO lv_amount
*      CURRENCY lwa_currency_total-waerk.
*
*    CONCATENATE lv_amount lwa_currency_total-waerk
*      INTO lv_info SEPARATED BY space.
*
*    lwa_list-typ = 'S'.
*    lwa_list-key = 'Total Net Value'.
*    lwa_list-info = lv_info.
*    APPEND lwa_list TO lt_list.
*  ENDLOOP.
*
*  CALL FUNCTION 'REUSE_ALV_COMMENTARY_WRITE'
*    EXPORTING
*      it_list_commentary = lt_list.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** 18. USER COMMAND - DOUBLE CLICK TO VA03
**---------------------------------------------------------------------*
*FORM user_command USING r_ucomm LIKE sy-ucomm
*                        rs_selfield TYPE slis_selfield.
*
*  IF r_ucomm = '&IC1'
*     AND rs_selfield-fieldname = 'VBELN'
*     AND rs_selfield-value IS NOT INITIAL.
*
*    SET PARAMETER ID 'AUN' FIELD rs_selfield-value.
*    CALL TRANSACTION 'VA03' AND SKIP FIRST SCREEN.
*
*  ENDIF.
*
*ENDFORM.
*
**---------------------------------------------------------------------*
** END OF REPORT
**---------------------------------------------------------------------*