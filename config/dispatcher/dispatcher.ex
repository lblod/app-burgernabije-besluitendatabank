defmodule Dispatcher do
  use Matcher
  define_accept_types [
    html: [ "text/html", "application/xhtml+html" ],
    json: [ "application/json", "application/vnd.api+json", "application/sparql-results+json" ]
  ]

  @any %{}
  @json %{ accept: %{ json: true } }
  @html %{ accept: %{ html: true } }

  # In order to forward the 'themes' resource to the
  # resource service, use the following forward rule:
  #
  # match "/themes/*path", @json do
  #   Proxy.forward conn, path, "http://resource/themes/"
  # end
  #
  # Run `docker-compose restart dispatcher` after updating
  # this file.

  #############################################################
  # IMPORTANT NOTES
  # Resource calls are wired through mu-cache again.
  #############################################################

  ###############
  # LOGIN
  ###############
  # GET /sessions are the zittingen (resources): keep these above the resources.
  post "/sessions/*path", @any do
    Proxy.forward conn, path, "http://login/sessions/"
  end

  delete "/sessions/*path", @any do
    Proxy.forward conn, path, "http://login/sessions/"
  end

  get "/sessions/current", @any do
    Proxy.forward conn, [], "http://login/sessions/current"
  end

  # Only on dev stacks (mocklogin is in docker-compose.dev.yml)
  match "/mock/sessions/*path", @any do
    Proxy.forward conn, path, "http://mocklogin/sessions/"
  end

  ###############
  # RESOURCES
  ###############
  get "/articles/*path", @any do
    Proxy.forward conn, path, "http://cache/articles/"
  end

  get "/administrative-units/*path", @any do
    Proxy.forward conn, path, "http://cache/administrative-units/"
  end

  get "/administrative-unit-classification-codes/*path", @any do
    Proxy.forward conn, path, "http://cache/administrative-unit-classification-codes/"
  end

  get "/agenda-item-handlings/*path", @any do
    Proxy.forward conn, path, "http://cache/agenda-item-handlings/"
  end

  get "/agenda-items/*path", @any do
    Proxy.forward conn, path, "http://cache/agenda-items/"
  end

  get "/governing-bodies/*path", @any do
    Proxy.forward conn, path, "http://cache/governing-bodies/"
  end

  get "/governing-body-classification-codes/*path", @any do
    Proxy.forward conn, path, "http://cache/governing-body-classification-codes/"
  end

  get "/locations/*path", @any do
    Proxy.forward conn, path, "http://cache/locations/"
  end

  get "/mandataries/*path", @any do
    Proxy.forward conn, path, "http://cache/mandataries/"
  end

  get "/memberships/*path", @any do
    Proxy.forward conn, path, "http://cache/memberships/"
  end

  get "/resolutions/*path", @any do
    Proxy.forward conn, path, "http://cache/resolutions/"
  end

  get "/sessions/*path", @any do
    Proxy.forward conn, path, "http://cache/sessions/"
  end

  get "/votes/*path", @any do
    Proxy.forward conn, path, "http://cache/votes/"
  end

  get "/reports/*path", @any do
    Proxy.forward conn, path, "http://cache/reports/"
  end

  get "/accounts/*path", @any do
    Proxy.forward conn, path, "http://cache/accounts/"
  end

  get "/users/*path", @any do
    Proxy.forward conn, path, "http://cache/users/"
  end

  get "/validationresults/*path", @any do
    Proxy.forward conn, path, "http://cache/validationresults/"
  end

  get "/validationshapes/*path", @any do
    Proxy.forward conn, path, "http://cache/validationshapes/"
  end

  ###############
  # SERVICES
  ###############

  # to generate uuids manually
  match "/uuid-generation/run/*_path", @json do
    Proxy.forward conn, [], "http://uuid-generation/run"
  end

  #################
  # prometheus reporting
  #################
  get "/metrics", @any do
    Proxy.forward conn, [], "http://metrics/metrics"
  end


  ###############################################################
  # SEARCH
  ###############################################################

  get "/search/sessions/search", @json do
    Proxy.forward conn, [], "http://search/sessions/search"
  end

  get "/search/agenda-items/search", @json do
    Proxy.forward conn, [], "http://search/agenda-items/search"
  end

  #################################################################
  #  Exports
  #################################################################

  match "/generate-reports/*path", @any do
    Proxy.forward conn, path, "http://report-generation/"
  end

  get "/download-exports/*path", @any do
    Proxy.forward conn, path, "http://download-exports/"
  end

  ###############
  # FRONTEND
  ###############
  match "/assets/*path", @any do
    Proxy.forward conn, path, "http://frontend/assets/"
  end

  match "/@appuniversum/*path", @any do
    Proxy.forward conn, path, "http://frontend/@appuniversum/"
  end

  match "/*_path", @html do
    Proxy.forward conn, [], "http://frontend/index.html"
  end

  #################
  # NOT FOUND
  #################
  match "/*_", %{ last_call: true } do
    send_resp( conn, 404, "Route not found.  See config/dispatcher.ex" )
  end
end
