defmodule ExNotion.Error do
  @moduledoc """
  Normalized error returned by `ExNotion.Client`.
  """

  @type t :: %__MODULE__{
          status: non_neg_integer() | nil,
          code: String.t(),
          message: String.t(),
          retry_after: non_neg_integer() | nil
        }

  defstruct [:status, :code, :message, :retry_after]

  @spec from_response(Req.Response.t()) :: t()
  def from_response(%Req.Response{} = response) do
    body = if is_map(response.body), do: response.body, else: %{}

    %__MODULE__{
      status: response.status,
      code: fetch(body, "code") || "request_failed",
      message: fetch(body, "message") || "Request failed with status #{response.status}.",
      retry_after: parse_retry_after(response.headers)
    }
  end

  @spec transport(term()) :: t()
  def transport(reason) do
    %__MODULE__{
      status: nil,
      code: "transport_error",
      message: format_reason(reason),
      retry_after: nil
    }
  end

  defp fetch(map, key) when is_map(map) do
    atom_key =
      case key do
        "code" -> :code
        "message" -> :message
      end

    Map.get(map, key) || Map.get(map, atom_key)
  end

  defp parse_retry_after(headers) when is_list(headers) do
    headers
    |> Enum.find_value(fn {name, value} ->
      if String.downcase(name) == "retry-after" do
        parse_integer(value)
      end
    end)
  end

  defp parse_retry_after(headers) when is_map(headers) do
    case Map.get(headers, "retry-after") do
      [value | _rest] -> parse_integer(value)
      value -> parse_integer(value)
    end
  end

  defp parse_retry_after(_), do: nil

  defp parse_integer(value) when is_binary(value) do
    case Integer.parse(value) do
      {integer, _rest} -> integer
      :error -> nil
    end
  end

  defp parse_integer(value) when is_integer(value), do: value
  defp parse_integer(_value), do: nil

  defp format_reason(%{__exception__: true} = exception), do: Exception.message(exception)
  defp format_reason(reason), do: inspect(reason)
end
