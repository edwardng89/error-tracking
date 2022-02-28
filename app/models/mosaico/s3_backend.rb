module Mosaico
  class S3Backend
    attr_reader :bucket, :base_path, :base_url

    # you'll need to know which bucket to keep the files in
    def initialize(base_path, base_url)
      @base_path = base_path
      @base_url = base_url

      if ENV['S3_BUCKET'].present?
        @bucket =
          Fog::Storage.new(
            provider: 'AWS',
            region: ENV['S3_REGION'],
            aws_access_key_id: ENV['AWS_KEY'],
            aws_secret_access_key: ENV['AWS_SECRET']
          )
        @directory = @bucket.directories.new(key: ENV['S3_BUCKET'])
        @listing = @bucket.directories.get(ENV['S3_BUCKET'])
      end
    end

    # Stores the file indicated by the "source" parameter
    # and names it using the "as" parameter. For example,
    # to store a file at /path/to/cat.png as cat.png, the
    # store method would be called with
    # ("/path/to/cat.png", as: "cat.png")
    def store(source, as:)
      if ENV['S3_BUCKET'].present?
        @directory.files.create(
          key: "uploads/mosaico/#{as}",
          body: File.open(source),
          public: true
        )
      else
        FileUtils.mkdir_p(@base_path)
        FileUtils.cp(source, File.join(@base_path, as))
      end
    end

    # Downloads the file from S3 and returns its local
    # file name. Consider using Ruby's Tempfile class to
    # store the temporary file.
    def retrieve(file)
      if ENV['S3_BUCKET'].present? && !file.match(/\d*x\d*\.png/)
        @listing.files.new(key: "uploads/mosaico/#{file}").url(Time.now + 60)
      else
        File.join(@base_path, file)
      end
    end

    # Returns the URL to the file. S3 URLs look something like
    # http://#{bucket}.s3.amazonaws.com/cat.png
    def url_to(file)
      if ENV['S3_BUCKET'].present? && !file.match(/\d*x\d*\.png/)
        @listing.files.new(key: "uploads/mosaico/#{file}").url(Time.now + 60)
      else
        Mosaico.url_join(@base_url, file)
      end
    end
  end
end
