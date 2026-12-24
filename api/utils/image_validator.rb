# frozen_string_literal: true

require 'base64'

module Utils
  # Validates advertisement images stored as Base64 (optionally as a data URI).
  module ImageValidator
    MAX_BYTES = 1_500_000
    MAX_IMAGES_PER_AD = 8
    ALLOWED_MIME = {
      'image/jpeg' => true,
      'image/png' => true,
      'image/gif' => true,
      'image/webp' => true
    }.freeze

    class InvalidImage < StandardError; end

    module_function

    def validate_list!(images)
      return if images.nil?

      raise InvalidImage, "Se permiten como máximo #{MAX_IMAGES_PER_AD} imágenes" if images.size > MAX_IMAGES_PER_AD

      images.each { |image| validate!(image) }
    end

    def validate!(payload)
      raise InvalidImage, 'La imagen es obligatoria' if payload.nil? || payload.to_s.strip.empty?

      mime_hint, encoded = split_data_uri(payload.to_s)
      decoded = decode!(encoded)
      raise InvalidImage, "La imagen supera el máximo de #{MAX_BYTES} bytes" if decoded.bytesize > MAX_BYTES

      mime = detect_mime(decoded)
      raise InvalidImage, 'Formato de imagen no soportado (use JPEG, PNG, GIF o WEBP)' unless ALLOWED_MIME[mime]
      if mime_hint && mime_hint != mime
        raise InvalidImage, 'El tipo MIME no coincide con el contenido de la imagen'
      end

      true
    end

    def split_data_uri(payload)
      if payload.start_with?('data:')
        header, encoded = payload.split(',', 2)
        raise InvalidImage, 'Data URI de imagen inválido' if encoded.nil? || encoded.empty?

        mime_hint = header[/\Adata:([^;]+)/, 1]
        [mime_hint, encoded]
      else
        [nil, payload]
      end
    end

    def decode!(encoded)
      Base64.strict_decode64(encoded.gsub(/\s+/, ''))
    rescue ArgumentError
      raise InvalidImage, 'La imagen no es Base64 válido'
    end

    def detect_mime(bytes)
      return 'image/jpeg' if bytes.start_with?("\xFF\xD8\xFF".b)
      return 'image/png' if bytes.start_with?("\x89PNG\r\n\x1A\n".b)
      return 'image/gif' if bytes.start_with?('GIF87a'.b) || bytes.start_with?('GIF89a'.b)
      return 'image/webp' if bytes.bytesize >= 12 && bytes.start_with?('RIFF'.b) && bytes.byteslice(8, 4) == 'WEBP'.b

      nil
    end
  end
end
