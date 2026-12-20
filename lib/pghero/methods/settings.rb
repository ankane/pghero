module PgHero
  module Methods
    module Settings
      def settings
        names =
          %i(
            max_connections shared_buffers effective_cache_size maintenance_work_mem
            wal_buffers random_page_cost effective_io_concurrency maintenance_io_concurrency
            work_mem jit wal_compression vacuum_buffer_usage_limit io_method min_wal_size max_wal_size
          )
        if server_version_num >= 190000
          names.delete(:jit)
        end
        if server_version_num < 180000
          names.delete(:io_method)
        end
        if server_version_num < 160000 || server_version_num >= 170000
          names.delete(:vacuum_buffer_usage_limit)
        end
        fetch_settings(names)
      end

      def autovacuum_settings
        fetch_settings %i(autovacuum autovacuum_max_workers autovacuum_vacuum_cost_limit autovacuum_vacuum_scale_factor autovacuum_analyze_scale_factor)
      end

      def vacuum_settings
        fetch_settings %i(vacuum_cost_limit)
      end

      private

      def fetch_settings(names)
        names.to_h { |name| [name, select_one("SHOW #{name}")] }
      end
    end
  end
end
