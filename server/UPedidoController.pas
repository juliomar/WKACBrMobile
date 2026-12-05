unit UPedidoController;

interface

uses
  System.Classes,
  MVCFramework,
  MVCFramework.Commons,
  UBaseController;

type
  [MVCPath('/api')]
  TPedidoController = class(TBaseController)
  private
    procedure GetNFCePDF(ANumero: Integer; ASerie: Integer);
    procedure GetNFCeXML(ANumero: Integer; ASerie: Integer);
    procedure GetNFCeEscPOS(ANumero: Integer; ASerie: Integer);
  public
    [MVCPath]
    [MVCHTTPMethod([httpGET])]
    procedure Index;

    [MVCPath('/produtos')]
    [MVCHTTPMethod([httpGET])]
    procedure GetProdutos;

    [MVCPath('/produtos/($AId)')]
    [MVCHTTPMethod([httpGET])]
    procedure GetProduto(AId: Integer);

    [MVCPath('/produtos/($AAtual)/($AQuantidade)')]
    [MVCHTTPMethod([httpGET])]
    procedure GetProdutosPaginado(AAtual, AQuantidade: Integer);

    [MVCPath('/clientes')]
    [MVCHTTPMethod([httpGET])]
    procedure GetClientes;

    [MVCPath('/clientes/($Aid)')]
    [MVCHTTPMethod([httpGET])]
    procedure GetCliente(Aid: Integer);

    [MVCPath('/pedido')]
    [MVCHTTPMethod([httpGET])]
    procedure GerarPedidoExemplo;

    [MVCPath('/pedido')]
    [MVCHTTPMethod([httpPOST])]
    procedure CreatePedido;

    [MVCPath('/pedido/($ANumero)/($ASerie)/($ATipo)')]
    [MVCHTTPMethod([httpGET])]
    procedure GetDFe(ANumero: Integer; ASerie: Integer; ATipo: string);
  end;

implementation

uses
  Data.DB,
  FireDAC.Comp.Client,
  System.SysUtils,

  UDatamoduleInterface,
  UPedidoClass,

  dfe.service;

{ TPedidoController }

procedure TPedidoController.Index;
begin
  ContentType := TMVCMediaType.TEXT_HTML;
  Render(
    '<h1>curso API NFC-e</h1>' +
    '<p>Curso de NFC-e com mobile utilizando DMVC framework e ACBr</p>'
  );
end;

procedure TPedidoController.GetClientes;
var
  TmpDataset: TDataSet;
begin
  TmpDataset := Service.GetClientes;
  try
    if TmpDataset.IsEmpty then
      Render(HTTP_STATUS.NotFound, 'Não existe nenhum cliente cadastrado na base de dados')
    else
      Render(TmpDataset);
  finally
    TmpDataset.Free;
  end;
end;

procedure TPedidoController.GetCliente(Aid: Integer);
var
  TmpDataset: TDataSet;
begin
  TmpDataset := Service.GetClienteById(Aid);
  try
    if TmpDataset.IsEmpty then
      Render(HTTP_STATUS.NotFound, Format('Não existe cliente cadastrado com o código "%d" na base de dados', [AId]))
    else
      Render(TmpDataset);
  finally
    TmpDataset.Free;
  end;
end;

procedure TPedidoController.GetProdutos;
var
  TmpDataset: TDataSet;
const
  QRY_STRLIKE = 'like';
begin
  if Context.Request.QueryStringParamExists(QRY_STRLIKE) then
    TmpDataset := Service.GetProdutoWhere(Context.Request.QueryStringParam(QRY_STRLIKE))
  else
    TmpDataset := Service.GetProdutos;

  try
    if TmpDataset.IsEmpty then
      Render(HTTP_STATUS.NotFound, 'Não existe nenhum produto cadastrado na base de dados')
    else
      Render(TmpDataset);
  finally
    TmpDataset.Free;
  end;
end;

procedure TPedidoController.GetProdutosPaginado(AAtual, AQuantidade: Integer);
var
  TmpDataset: TFDQuery;
begin
  TmpDataset := Service.GetProdutosPaginado(AAtual, AQuantidade);
  try
    if TmpDataset.IsEmpty then
      Render(HTTP_STATUS.NotFound, 'Não existe nenhum produto cadastrado na base de dados')
    else
      Render(TmpDataset);
  finally
    TmpDataset.Free;
  end;
end;

procedure TPedidoController.GetProduto(AId: Integer);
var
  TmpDataset: TDataSet;
begin
  TmpDataset := Service.GetProdutoById(AId);
  try
    if TmpDataset.IsEmpty then
      Render(HTTP_STATUS.NotFound, Format('Não existe produto cadastrado com o código "%d" na base de dados', [AId]))
    else
      Render(TmpDataset);
  finally
    TmpDataset.Free;
  end;
end;

procedure TPedidoController.GetDFe(ANumero, ASerie: Integer; ATipo: string);
begin
  if ATipo.ToUpper = 'XML' then
    GetNFCeXML(ANumero, ASerie)
  else
  if ATipo.ToUpper = 'PDF' then
    GetNFCePDF(ANumero, ASerie)
  else
  if ATipo.ToUpper = 'ESCPOS' then
    GetNFCeEscPOS(ANumero, ASerie)
  else
    raise Exception.CreateFmt('Tipo de saída desconhecido: "%s" (valores válidos: XML, PDF, ESCPOS)', [ATipo]);
end;

procedure TPedidoController.GetNFCeXML(ANumero, ASerie: Integer);
begin
  ContentType := TMVCMediaType.APPLICATION_XML;
  Render(Datamodule.GerarXML(ANumero, ASerie));
end;

procedure TPedidoController.GetNFCePDF(ANumero, ASerie: Integer);
var
  PathPDF: string;
  StreamPDF: TMemoryStream;
begin
  ContentType := TMVCMediaType.APPLICATION_PDF;

  PathPDF := Datamodule.GerarPDF(ANumero, ASerie);

  StreamPDF := TMemoryStream.Create;
  try
    StreamPDF.LoadFromFile(PathPDF);
    Render(StreamPDF);
  finally
    StreamPDF.Free;
  end;
end;

procedure TPedidoController.GetNFCeEscPOS(ANumero, ASerie: Integer);
var
  PathArqEscPOS: string;
  StreamArqEscPOS: TMemoryStream;
begin
  ContentType := TMVCMediaType.TEXT_PLAIN;

  PathArqEscPOS := Datamodule.GerarEscPOS(ANumero, ASerie);

  StreamArqEscPOS := TMemoryStream.Create;
  try
    StreamArqEscPOS.LoadFromFile(PathArqEscPOS);
    Render(StreamArqEscPOS);
  finally
    StreamArqEscPOS.Free;
  end;
end;

procedure TPedidoController.CreatePedido;
var
  oPedido: TPedido;
  StrRetorno: string;
begin
  try
    oPedido := Context.Request.BodyAs<TPedido>;
    try
      if oPedido.Itens.Count <= 0 then
        raise Exception.Create('Nenhum item foi informado!');

      Datamodule.PreencherDFe(oPedido);
      StrRetorno := Datamodule.Enviar;

      Render(StrRetorno);
    finally
      oPedido.Free;
    end;
  except
    on E: Exception do
      Render(HTTP_STATUS.InternalServerError, E.Message);
  end;
end;

procedure TPedidoController.GerarPedidoExemplo;
var
  I: Integer;
  oPedido: TPedido;
  oPedidoItem: TPedidoItem;
begin
  oPedido := TPedido.Create;
  try
    oPedido.CPF  := '';
    oPedido.Nome := '';

    for I := 1 to 5 do
    begin
      oPedidoItem := TPedidoItem.Create;
      oPedidoItem.Id         := I;
      oPedidoItem.Descricao  := 'Descricao teste ' + I.ToString;
      oPedidoItem.Valor      := I * 10;
      oPedidoItem.Quantidade := I;

      oPedido.Itens.Add(oPedidoItem);
    end;

    Render(oPedido);
  finally
    oPedido.Free;
  end;
end;

end.
