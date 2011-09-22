class MacaccCollection < FileCollection

  Revision_info=CbrainFileRevision[__FILE__]

  reset_viewers 
  has_viewer    :macacc_collection

  has_content   :model_file
  has_content   :method  => :get_vertex, :type => :gzip
                               
  private

  #Build the path to the Macacc file associated with the vertex selected and 
  #parameters provided by interface
  def build_path(modality,sk,stat,vertex) 
    stat=get_stat_path(stat)
    modality=get_modality_path(modality)
    #if the stat is invalid return false to show an error
    if stat and modality
      "#{modality}/ICBM152_#{sk}/#{stat}#{vertex}.txt.gz"
    else
      {:file => "public/404.html", :status => "404"}
    end
  end
  
  #Generate the modality folder name  in path
  def get_modality_path(modality)
    if modality == "CT"
      "ICBM152_#{modality}_MACACC_mean"
    else
      "ICBM152_#{modality}_MACACC_size"
    end
  end

  # Generate the statistic folder name in path
  def get_stat_path(stat)#:nodoc
    if stat == "P1"
      "RTF_C_map/RTF_C_"
    elsif stat == "P2"
      "RTF_V_map/RTF_"
    elsif stat == "T"
      "T_map/T_"
    else
      false
    end

  end

  def get_model#:nodoc
    #pending implementatino
  end

  ###############################
  #
  # Content loaders
  #
  ###############################

  def model_file
    "public/models/surf_reg_model_both.obj" 
  end

  def vertex_file(modality, sk, statistic, vertex)
    path = build_path(modality, sk, statistic, vertex)
    if path #make sure the path returned is valid
      data = ""
      self.provider_readhandle(path) do |f|
        data = f.read
      end
      data
    end
  end
end
